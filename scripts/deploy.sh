#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-$HOME/aplicacao}"
ENV_FILE="${ENV_FILE:-$HOME/.env-aplicacao}"
APP_PORT="${APP_PORT:-8000}"
HEALTH_PATH="${HEALTH_PATH:-/api/health/}"
WSGI_MODULE="${WSGI_MODULE:-config.wsgi:application}"
SRC_DIR="$(pwd)"
DEPLOY_SHA="$(git rev-parse HEAD)"

export PATH="$HOME/.local/bin:$PATH"

if [ ! -f "$ENV_FILE" ]; then
    echo "ERRO: arquivo de ambiente nao encontrado."
    exit 1
fi

echo ">> Implantando commit: $DEPLOY_SHA"

echo ">> Sincronizando codigo"
mkdir -p "$APP_DIR"

rsync -a --delete \
    --exclude '.git' \
    --exclude 'venv' \
    --exclude 'db.sqlite3' \
    --exclude 'app.pid' \
    --exclude '*.log' \
    --exclude '.deploy-version' \
    "$SRC_DIR"/ "$APP_DIR"/

cd "$APP_DIR"

echo ">> Ambiente virtual e dependencias"

if [ ! -x venv/bin/python ]; then
    uv venv --python 3.11 --seed venv
fi

source venv/bin/activate

python -m pip install -r requirements.txt
python -m pip check

echo ">> Configuracao e migracoes"

source "$ENV_FILE"

python manage.py check
python manage.py migrate --noinput

echo ">> Parando versao anterior"

if [ -f app.pid ]; then
    PID="$(cat app.pid)"

    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"

        for _ in $(seq 1 30); do
            kill -0 "$PID" 2>/dev/null || break
            sleep 1
        done

        if kill -0 "$PID" 2>/dev/null; then
            echo "ERRO: versao anterior continua em execucao."
            exit 1
        fi
    fi

    rm -f app.pid
fi

echo ">> Iniciando aplicacao"

gunicorn "$WSGI_MODULE" \
    --bind 127.0.0.1:"$APP_PORT" \
    --workers 2 \
    --daemon \
    --pid app.pid \
    --access-logfile app-access.log \
    --error-logfile app-error.log

echo ">> Verificando disponibilidade"

for i in $(seq 1 15); do
    if [ -f app.pid ] &&
       kill -0 "$(cat app.pid)" 2>/dev/null &&
       curl -fsS --max-time 5 -o /dev/null \
       "http://127.0.0.1:${APP_PORT}${HEALTH_PATH}"; then

        printf '%s\n' "$DEPLOY_SHA" > .deploy-version

        echo "Aplicacao disponivel (tentativa $i)"
        echo "Commit implantado: $DEPLOY_SHA"
        exit 0
    fi

    sleep 2
done

echo "FALHA na verificacao da aplicacao."
tail -n 30 app-error.log || true
exit 1
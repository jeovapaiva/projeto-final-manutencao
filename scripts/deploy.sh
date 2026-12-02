#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-$HOME/aplicacao}"
ENV_FILE="${ENV_FILE:-$HOME/.env-aplicacao}"
APP_PORT="${APP_PORT:-8000}"
HEALTH_PATH="${HEALTH_PATH:-/api/health/}"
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

echo ">> Reiniciando aplicacao via systemd"
sudo -n /usr/bin/systemctl restart projeto-final-django.service

echo ">> Verificando disponibilidade"

for i in $(seq 1 15); do
    if systemctl is-active --quiet projeto-final-django.service &&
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
systemctl status projeto-final-django.service --no-pager || true
exit 1

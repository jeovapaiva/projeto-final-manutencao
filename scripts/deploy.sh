#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-$HOME/aplicacao}"
ENV_FILE="${ENV_FILE:-$HOME/.env-aplicacao}"
APP_PORT="${APP_PORT:-8000}"
HEALTH_PATH="${HEALTH_PATH:-/schema/}"
WSGI_MODULE="${WSGI_MODULE:-config.wsgi:application}"
SRC_DIR="$(pwd)"

export PATH="$HOME/.local/bin:$PATH"

if [ ! -f "$ENV_FILE" ]; then
  echo "ERRO: $ENV_FILE nao encontrado. Rode scripts/preparar-ambiente.sh antes."
  exit 1
fi

echo ">> Sincronizando codigo para $APP_DIR"
mkdir -p "$APP_DIR"
rsync -a --delete \
  --exclude '.git' --exclude 'venv' --exclude 'db.sqlite3' \
  --exclude 'app.pid' --exclude '*.log' \
  "$SRC_DIR"/ "$APP_DIR"/

cd "$APP_DIR"

echo ">> Ambiente virtual e dependencias"
if [ ! -x venv/bin/python ]; then
  uv venv --python 3.11 --seed venv
fi
source venv/bin/activate
python -m pip install -r requirements.txt

echo ">> Configuracao e migracoes"
source "$ENV_FILE"
python manage.py check
python manage.py migrate --noinput

echo ">> Parando versao anterior"
if [ -f app.pid ] && kill -0 "$(cat app.pid)" 2>/dev/null; then
  kill "$(cat app.pid)"
  for _ in $(seq 1 10); do
    kill -0 "$(cat app.pid)" 2>/dev/null || break
    sleep 1
  done
fi

echo ">> Iniciando aplicacao"
gunicorn "$WSGI_MODULE" \
  --bind 0.0.0.0:"$APP_PORT" --workers 2 --daemon \
  --pid app.pid \
  --access-logfile app-access.log --error-logfile app-error.log

echo ">> Health check em http://127.0.0.1:${APP_PORT}${HEALTH_PATH}"
for i in $(seq 1 15); do
  if curl -fsS -o /dev/null "http://127.0.0.1:${APP_PORT}${HEALTH_PATH}"; then
    echo "Aplicacao no ar (tentativa $i)"
    exit 0
  fi
  sleep 2
done

echo "FALHA no health check. Ultimas linhas do log:"
tail -n 30 app-error.log || true
exit 1

#!/usr/bin/env bash

set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "Execute este script com o usuario de implantacao, sem root."
    exit 1
fi

umask 077

echo "Instalando uv..."
if [ ! -x "$HOME/.local/bin/uv" ]; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi

export PATH="$HOME/.local/bin:$PATH"

echo "Instalando Python 3.11..."
uv python install 3.11

echo "Preparando diretorios..."
mkdir -p "$HOME/aplicacao"
mkdir -p "$HOME/actions-runner-cd"

echo "Obtendo o projeto..."
if [ ! -d "$HOME/aplicacao/.git" ]; then
    git clone https://github.com/jeovapaiva/projeto-final-manutencao.git "$HOME/aplicacao"
fi

cd "$HOME/aplicacao"

echo "Preparando ambiente virtual..."
if [ ! -x venv/bin/python ]; then
    uv venv --python 3.11 --seed venv
fi
source venv/bin/activate

echo "Instalando dependencias..."
python -m pip install -r requirements.txt
python -m pip check

echo "Configurando variaveis de ambiente..."
if [ ! -f "$HOME/.env-aplicacao" ]; then
    cat > "$HOME/.env-aplicacao" <<ENV
export DJANGO_SECRET_KEY='$(python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())")'
export DJANGO_DEBUG=False
export DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1
ENV
fi

chmod 600 "$HOME/.env-aplicacao"
source "$HOME/.env-aplicacao"

echo "Preparando banco de dados..."
python manage.py migrate
python manage.py check

echo "Ambiente preparado com sucesso!"
echo "O registro do runner deve ser realizado separadamente."

# Configuracao do systemd

Apos preparar o ambiente remoto, execute como administrador:

    cp deploy/projeto-final-django.service /etc/systemd/system/
    systemctl daemon-reload
    systemctl enable --now projeto-final-django.service

Configure a permissao com:

    visudo -f /etc/sudoers.d/projeto-final-django

Adicione:

    implantacao ALL=(root) NOPASSWD: /usr/bin/systemctl restart projeto-final-django.service

Verifique a aplicacao:

    systemctl is-active projeto-final-django.service
    curl -i http://127.0.0.1:8000/api/health/

O systemd mantem o Gunicorn independente do runner.
Ajuste os caminhos e o usuario conforme o ambiente remoto.

"""Configuração da aplicação de usuários."""

from django.apps import AppConfig


class UsersConfig(AppConfig):
    """Define as configurações da aplicação de usuários."""

    default_auto_field = "django.db.models.BigAutoField"
    name = "users"

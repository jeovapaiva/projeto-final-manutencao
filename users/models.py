"""Modelos de dados dos perfis de usuários."""

from django.conf import settings
from django.db import models


class UserProfileExample(models.Model):
    """Representa o perfil de um usuário."""

    phone_number = models.CharField(max_length=12)
    address = models.CharField(max_length=150)
    birth_date = models.DateField()
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE
    )

    class Meta:
        verbose_name = "Profile"
        verbose_name_plural = "Profiles"

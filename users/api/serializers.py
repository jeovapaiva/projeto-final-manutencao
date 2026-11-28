"""Serializadores da API de perfis de usuários."""

from rest_framework import serializers

from users.models import UserProfileExample


class UserProfileExampleSerializer(serializers.ModelSerializer):
    """Serializa os dados dos perfis de usuários."""

    class Meta:
        model = UserProfileExample
        fields = ['id', 'address', 'phone_number', 'birth_date', 'user']

"""Testes automatizados da API de perfis de usuários."""

from datetime import date

from django.contrib.auth import get_user_model
from django.test import TestCase
from rest_framework.test import APIClient

from users.models import UserProfileExample


class UserProfileTestCase(TestCase):
    """Valida as funcionalidades da API de perfis."""

    def setUp(self):
        """Prepara os dados utilizados nos testes."""
        self.client = APIClient()

        self.user = get_user_model().objects.create_user(
            username="usuario_teste"
        )

        self.profile = UserProfileExample.objects.create(
            user=self.user,
            address="Rua de Teste",
            phone_number="84999999999",
            birth_date=date(2000, 1, 1)
        )

    def test_list_profiles(self):
        """Verifica a listagem dos perfis."""
        response = self.client.get("/users/")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.data), 1)

    def test_get_profile(self):
        """Verifica a consulta de um perfil existente."""
        response = self.client.get(
            f"/users/{self.profile.pk}/"
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data["address"], "Rua de Teste")

    def test_profile_not_found(self):
        """Verifica a consulta de um perfil inexistente."""
        response = self.client.get("/users/999999/")

        self.assertEqual(response.status_code, 404)

    def test_update_profile(self):
        """Verifica a atualização de um perfil."""
        data = {
            "address": "Novo Endereco",
            "phone_number": "84888888888",
            "birth_date": "2000-01-01",
            "user": self.user.pk
        }

        response = self.client.put(
            f"/users/{self.profile.pk}/",
            data,
            format="json"
        )

        self.assertEqual(response.status_code, 200)

        self.profile.refresh_from_db()

        self.assertEqual(self.profile.address, "Novo Endereco")
        self.assertEqual(self.profile.phone_number, "84888888888")

    def test_post_not_allowed(self):
        """Verifica se a criação via POST está bloqueada."""
        response = self.client.post(
            "/users/",
            {},
            format="json"
        )

        self.assertEqual(response.status_code, 405)

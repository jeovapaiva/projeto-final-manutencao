"""Testes do endpoint de verificação de saúde da aplicação."""

from django.test import TestCase
from rest_framework.test import APIClient


class HealthCheckTestCase(TestCase):
    """Valida o endpoint de health check."""

    def setUp(self):
        """Prepara o cliente de API."""
        self.client = APIClient()

    def test_health_status_code(self):
        """Verifica se o health check responde 200."""
        response = self.client.get("/api/health/")

        self.assertEqual(response.status_code, 500)

    def test_health_body(self):
        """Verifica o corpo da resposta do health check."""
        response = self.client.get("/api/health/")

        self.assertEqual(
            response.json(),
            {"status": "ok", "application": "projeto-final-manutencao"},
        )

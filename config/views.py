"""Views utilitárias do projeto."""

from rest_framework.decorators import (
    api_view,
    authentication_classes,
    permission_classes,
)
from rest_framework.permissions import AllowAny
from rest_framework.response import Response


@api_view(["GET"])
@authentication_classes([])
@permission_classes([AllowAny])
def health(_request):
    """Retorna o estado da aplicação."""
    return Response({"status": "ok", "application": "projeto-final-manutencao"})

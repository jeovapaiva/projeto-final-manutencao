"""Views da API de perfis de usuários."""

from rest_framework.viewsets import ModelViewSet
from rest_framework.permissions import AllowAny

from users.api.serializers import UserProfileExampleSerializer
from users.models import UserProfileExample


class UserProfileExampleViewSet(ModelViewSet):  # pylint: disable=too-many-ancestors
    """Disponibiliza a consulta e atualização dos perfis."""

    serializer_class = UserProfileExampleSerializer
    permission_classes = [AllowAny]
    queryset = UserProfileExample.objects.all()
    http_method_names = ['get', 'put']

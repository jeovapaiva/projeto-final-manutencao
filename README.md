# Projeto Final - Manutenção de Software

## 1. Apresentação

Projeto desenvolvido para a disciplina de Manutenção de Software
da Universidade Federal Rural do Semi-Árido (UFERSA).

O objetivo é implementar um processo de integração contínua (CI)
e entrega contínua (CD) em uma aplicação Django REST Framework,
utilizando análise estática, testes automatizados e implantação
em um ambiente remoto Linux.

## 2. Tecnologias utilizadas

- Python 3.11
- Django 4.2.3
- Django REST Framework 3.14.0
- SQLite
- Git e GitHub
- GitHub Actions
- Pylint
- Pre-commit
- Pytest
- SonarQube Cloud
- Ubuntu 24.04
- GitHub Actions Self-hosted Runner (previsto)

## 3. Estrutura do projeto

- config/: configurações e rotas da aplicação.
- users/: modelos, funcionalidades e testes de usuários.
- users/api/: views e serializers da API.
- requirements.txt: dependências da aplicação.
- requirements-dev.txt: dependências de desenvolvimento.
- .pylintrc: configuração da análise estática.
- .pre-commit-config.yaml: configuração do pre-commit.
- sonar-project.properties: configuração do SonarQube.
- pytest.ini: configuração dos testes automatizados.

## 4. Instalação local

Requisitos: Git e Python 3.11 com suporte a ambientes virtuais.

Clone o repositório:

```bash
git clone https://github.com/jeovapaiva/projeto-final-manutencao.git
cd projeto-final-manutencao
```

Crie e ative o ambiente virtual:

```bash
python3.11 -m venv venv
source venv/bin/activate
```

Instale as dependências:

```bash
python -m pip install -r requirements-dev.txt
```

Configure as variáveis de ambiente:

```bash
export DJANGO_SECRET_KEY="$(python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())')"
export DJANGO_DEBUG=True
export DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1
```

As variáveis devem ser configuradas novamente ao iniciar
uma nova sessão do terminal.

Prepare o banco de dados:

```bash
python manage.py migrate
python manage.py check
```

Inicie a aplicação:

```bash
python manage.py runserver
```

## 5. Endpoints da aplicação

| Método | Endpoint | Finalidade |
|--------|----------|------------|
| GET | /users/ | Listar perfis de usuários |
| GET | /users/{id}/ | Consultar um perfil |
| PUT | /users/{id}/ | Atualizar um perfil |
| POST | /api/token-auth/ | Obter token de autenticação |
| GET | /swagger/ | Consultar a documentação da API |
| GET | /schema/ | Consultar o esquema da API |

Para verificar o funcionamento da aplicação:

```bash
curl -i http://127.0.0.1:8000/users/
```

O resultado esperado é HTTP 200 OK.

## 6. Análise estática

O Pylint é utilizado para identificar problemas de qualidade
e padronização do código.

```bash
python -m pylint config users users/api/serializers.py users/api/views.py manage.py
```

Para instalar e executar o pre-commit:

```bash
pre-commit install
pre-commit run --all-files
```

## 7. Testes automatizados

Execute:

```bash
python -m pytest -v
```

Os testes implementados inicialmente verificam:

- Listagem de perfis.
- Consulta de um perfil.
- Atualização de um perfil.
- Consulta de perfil inexistente.
- Rejeição de método HTTP não permitido.

## 8. SonarQube Cloud

O projeto utiliza o SonarQube Cloud para análise da qualidade
do código.

Organização: jeovapaiva

Chave do projeto: jeovapaiva_projeto-final-manutencao

A autenticação para integração com o GitHub Actions utiliza
o segredo SONAR_TOKEN, armazenado no GitHub Secrets.

Painel de análise:

https://sonarcloud.io/summary/overall?id=jeovapaiva_projeto-final-manutencao

## 9. Integração e entrega contínuas

A arquitetura prevista utiliza:

- CI executado na infraestrutura do GitHub Actions.
- Verificação de qualidade com pre-commit e Pylint.
- Execução dos testes automatizados com pytest.
- Análise de qualidade com SonarQube Cloud.
- CD executado em um ambiente remoto Linux.
- Self-hosted Runner dedicado à implantação.
- Implantação somente após aprovação das verificações obrigatórias.

A integração completa do pipeline está em desenvolvimento.

## 10. Ambiente remoto

A instalação da aplicação foi validada no Ubuntu 24.04,
utilizando Python 3.11.18, ambiente virtual e SQLite.

As migrações foram executadas com sucesso e o endpoint
/users/ retornou HTTP 200 OK.

O registro definitivo do runner e a validação da implantação
automática ainda estão pendentes.

O ambiente é destinado à demonstração acadêmica, não à
utilização em produção.

## 11. Segurança

- Chaves secretas não devem ser armazenadas no repositório.
- O banco de dados local não deve ser versionado.
- O modo DEBUG deve permanecer desativado na implantação.
- O runner remoto deve executar somente código confiável.

## 12. Projeto original

Este trabalho foi desenvolvido a partir do DRF Quick Project,
disponibilizado pela equipe LISA da UFERSA.

https://github.com/lisa-ufersa/django-quickproject

A licença original foi preservada no arquivo LICENSE.

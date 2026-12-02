# Projeto Final — Manutenção de Software

## 1. Apresentação

Projeto desenvolvido para a disciplina de Manutenção de Software da Universidade Federal Rural do Semi-Árido (UFERSA).

O objetivo é implementar um pipeline de integração contínua (CI) e implantação contínua (CD) em uma aplicação Django REST Framework, automatizando a análise de qualidade, os testes e a implantação em um ambiente Linux remoto.

A aplicação utiliza como base o projeto django-quickproject, desenvolvido pelo LISA-UFERSA.

## 2. Integrantes

- Jeova Pereira de Paiva Junior
- Ludmila Costa Monteiro
- Francisco Porfirio de Oliveira Neto
- Servolo Pedro da Silva

## 3. Tecnologias utilizadas

- Python 3.11
- Django 4.2.3
- Django REST Framework 3.14
- SQLite
- Git e GitHub
- GitHub Actions
- Pylint
- pre-commit
- pytest
- pytest-django
- pytest-cov
- SonarQube Cloud
- Gunicorn
- Ubuntu 24.04 LTS
- Self-hosted runner
- Bash

## 4. Estrutura do projeto

```text
projeto-final-manutencao/
├── .github/
│   └── workflows/
│       └── ci.yml
├── config/
├── users/
├── scripts/
│   ├── preparar-ambiente.sh
│   └── deploy.sh
├── deploy/
│   ├── README.md
│   └── projeto-final-django.service
├── .coveragerc
├── .gitignore
├── .pre-commit-config.yaml
├── .pylintrc
├── manage.py
├── pytest.ini
├── requirements.txt
├── requirements-dev.txt
├── sonar-project.properties
└── README.md
```

## 5. Instalação e execução local

### 5.1. Clonar o repositório

```bash
git clone https://github.com/jeovapaiva/projeto-final-manutencao.git
cd projeto-final-manutencao
```

### 5.2. Criar o ambiente virtual

```bash
python3.11 -m venv venv
source venv/bin/activate
```

### 5.3. Instalar as dependências

```bash
python -m pip install --upgrade pip
python -m pip install -r requirements-dev.txt
```

### 5.4. Configurar as variáveis de ambiente

```bash
export DJANGO_SECRET_KEY="$(python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())')"
export DJANGO_DEBUG=True
export DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1
```

### 5.5. Preparar o banco de dados

```bash
python manage.py migrate
python manage.py check
```

### 5.6. Executar a aplicação

```bash
python manage.py runserver
```

A aplicação estará disponível em:

http://127.0.0.1:8000/

## 6. Endpoints da aplicação

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | /users/ | Listar perfis |
| GET | /users/{id}/ | Consultar perfil |
| PUT | /users/{id}/ | Atualizar perfil |
| POST | /api/token-auth/ | Obter token de autenticação |
| GET | /api/health/ | Verificar disponibilidade da aplicação |
| GET | /swagger/ | Documentação interativa da API |
| GET | /schema/ | Esquema da API |

### Verificação de disponibilidade

```bash
curl -i http://127.0.0.1:8000/api/health/
```

Resposta esperada:

```json
{"status": "ok"}
```

Código HTTP esperado: 200 OK.

## 7. Análise de qualidade

### 7.1. Pylint

O Pylint é utilizado para identificar problemas de qualidade, organização e manutenção do código Python.

```bash
python -m pylint config users users/api/serializers.py users/api/views.py manage.py
```

### 7.2. pre-commit

O pre-commit automatiza a execução das verificações de qualidade antes da criação dos commits.

```bash
pre-commit install
pre-commit run --all-files
```

As mesmas verificações são executadas automaticamente pelo pipeline de CI.

## 8. Testes automatizados

Os testes automatizados utilizam pytest e pytest-django.

A aplicação possui sete testes:

- Consulta de perfil existente.
- Listagem de perfis.
- Verificação de método POST não permitido.
- Consulta de perfil inexistente.
- Atualização de perfil.
- Verificação do código HTTP do health check.
- Verificação do conteúdo da resposta do health check.

Para executar os testes:

```bash
python -m pytest -v
```

### 8.1. Cobertura de código

O pytest-cov é utilizado para calcular a cobertura dos testes.

A configuração presente no arquivo pytest.ini permite gerar automaticamente o relatório de cobertura no arquivo coverage.xml.

Esse relatório é utilizado pelo SonarQube Cloud e disponibilizado como artefato no GitHub Actions.

## 9. SonarQube Cloud

O SonarQube Cloud é utilizado para realizar a análise estática do código, identificando problemas relacionados à segurança, confiabilidade e manutenibilidade.

Configurações do projeto:

- Organização: jeovapaiva
- Project Key: jeovapaiva_projeto-final-manutencao
- Arquivo de configuração: sonar-project.properties
- Relatório de cobertura: coverage.xml
- GitHub Secret: SONAR_TOKEN

Painel de análise:

https://sonarcloud.io/summary/overall?id=jeovapaiva_projeto-final-manutencao

A análise é integrada ao pipeline de CI e executada na branch main.

O Quality Gate é utilizado como uma das condições de aprovação da integração contínua. Uma reprovação na análise obrigatória impede a implantação automática.

O token de autenticação é armazenado no GitHub Secrets e não é incluído no código-fonte.

## 10. Integração contínua (CI)

O workflow de integração contínua está localizado em:

.github/workflows/ci.yml

A execução ocorre na infraestrutura do GitHub Actions, utilizando ubuntu-latest.

O pipeline realiza as seguintes atividades:

1. Obtenção do código-fonte.
2. Configuração do Python 3.11.
3. Instalação das dependências.
4. Execução do pre-commit e Pylint.
5. Execução dos testes automatizados.
6. Geração e armazenamento do relatório de cobertura.
7. Análise do SonarQube Cloud na branch main.
8. Verificação do Quality Gate.

Caso uma etapa obrigatória apresente falha, o CI não será aprovado e a implantação automática não será executada.

## 11. Implantação contínua (CD)

A implantação contínua utiliza o job deploy do workflow .github/workflows/ci.yml, integrado ao job ci por meio de needs: ci.

A implantação ocorre automaticamente após a conclusão bem-sucedida do CI, referente a um push na branch main do próprio repositório.

O CD utiliza exatamente a versão do código aprovada pelo CI.

### 11.1. Fluxo do pipeline

```mermaid
flowchart TD
    A[Push na branch main] --> B[GitHub Actions - CI]
    B --> C[Pre-commit e Pylint]
    C --> D[Testes automatizados]
    D --> E[SonarQube Cloud]
    E --> F{CI aprovado?}
    F -->|Nao| G[Implantacao bloqueada]
    F -->|Sim| H[Self-hosted runner]
    H --> I[Script de deploy]
    I --> J[Systemd e Gunicorn]
    J --> K[Health check]
    K --> L{Aplicacao disponivel?}
    L -->|Sim| M[Implantacao concluida]
    L -->|Nao| N[Falha na implantacao]
```

## 12. Ambiente remoto

O ambiente de implantação foi configurado em um computador do laboratório da UFERSA.

### Configurações

| Item | Configuração |
|------|-------------|
| Sistema operacional | Ubuntu 24.04 LTS |
| Arquitetura | Linux x64 |
| Python | 3.11 |
| Usuário de implantação | implantacao |
| Servidor da aplicação | Gunicorn |
| Porta da aplicação | 8000 |
| Banco de dados | SQLite |
| Runner | usuario-HP-EliteDesk-800-G4-SFF |
| Label personalizada | django-cd |

### Diretórios utilizados

| Finalidade | Caminho |
|------------|---------|
| Aplicação | /home/implantacao/aplicacao |
| Ambiente virtual | /home/implantacao/aplicacao/venv |
| Runner | /home/implantacao/actions-runner-cd |
| Variáveis de ambiente | /home/implantacao/.env-aplicacao |

O runner foi configurado como um serviço do systemd, permitindo sua inicialização automática quando o computador é ligado.

## 13. Reprodução do ambiente remoto

Em um ambiente Ubuntu autorizado para implantação, instalar as dependências do sistema:

```bash
sudo apt-get update
sudo apt-get install -y git curl wget ca-certificates python3 python3-pip python3-venv rsync
```

Criar um usuário dedicado:

```bash
sudo useradd -m -s /bin/bash implantacao
sudo su - implantacao
```

Obter o script de preparação:

```bash
curl -fsSLo ~/preparar-ambiente.sh https://raw.githubusercontent.com/jeovapaiva/projeto-final-manutencao/main/scripts/preparar-ambiente.sh
```

Executar:

```bash
bash ~/preparar-ambiente.sh
```

O script realiza:

- Instalação do uv.
- Instalação do Python 3.11.
- Criação dos diretórios.
- Clonagem do repositório.
- Criação do ambiente virtual.
- Instalação das dependências.
- Configuração das variáveis de ambiente.
- Execução das migrações.
- Verificação da aplicação.

### 13.1. Configuração do runner

No repositório GitHub, acessar:

Settings > Actions > Runners > New self-hosted runner

Selecionar Linux e arquitetura x64.

Executar os comandos de download, extração e registro disponibilizados pelo GitHub, utilizando o usuário implantacao.

Adicionar a label:

```text
django-cd
```

Após o registro, instalar o serviço:

```bash
sudo /home/implantacao/actions-runner-cd/svc.sh install implantacao
```

Iniciar e verificar:

```bash
cd /home/implantacao/actions-runner-cd
sudo ./svc.sh start
sudo ./svc.sh status
```

O token de registro deve ser obtido diretamente no GitHub.

## 14. Script de implantação

O arquivo scripts/deploy.sh automatiza a implantação da aplicação.

Suas principais responsabilidades são:

1. Receber o código aprovado pelo CI.
2. Sincronizar os arquivos da aplicação.
3. Preservar o banco de dados e o ambiente virtual.
4. Instalar ou atualizar as dependências.
5. Carregar as variáveis de ambiente.
6. Executar as verificações do Django.
7. Aplicar as migrações.
8. Reiniciar o serviço da aplicação por meio do systemd.
9. Verificar a disponibilidade do endpoint de health check.
10. Registrar o commit implantado no arquivo .deploy-version.

## 15. Validação do pipeline

Os seguintes cenários são utilizados para validar o funcionamento do CI/CD:

| Cenário | Resultado esperado |
|---------|-------------------|
| Falha intencional no Pylint | CI reprovado e implantação bloqueada |
| Falha intencional no pytest | CI reprovado e implantação bloqueada |
| Aprovação das verificações | Implantação automática |
| Alteração válida na aplicação | Atualização automática da versão implantada |

As execuções podem ser acompanhadas na página:

https://github.com/jeovapaiva/projeto-final-manutencao/actions

### 15.1. Resultados confirmados

| Verificação | Resultado |
|-------------|-----------|
| Testes automatizados | 7 aprovados |
| Cobertura local | 86% |
| Quality Gate | Aprovado na execução analisada |
| Pipeline CI/CD #37 | Implantação aprovada |
| Pipeline CI/CD #39 | Reimplantação aprovada |
| Commit da reimplantação | 9c0091b |
| Serviço systemd | Ativo após a implantação |
| Endpoint /api/health/ | HTTP 200 |
| Endpoint /users/ | HTTP 200 |

A reimplantação automática foi comprovada pela inclusão do campo application na resposta do endpoint de saúde, sem reinicialização manual do serviço.

## 16. Segurança

As seguintes medidas são utilizadas no projeto:

- Armazenamento de credenciais em variáveis de ambiente.
- Utilização do GitHub Secrets para o SonarQube Cloud.
- Exclusão do banco de dados do controle de versão.
- Execução do runner com usuário dedicado, sem privilégios administrativos gerais.
- Permissão sudo restrita ao reinício do serviço da aplicação.
- Restrição da implantação à branch main.
- Implantação condicionada à aprovação do CI.
- Utilização de DEBUG=False no ambiente remoto.

Por se tratar de um projeto acadêmico, o ambiente não foi desenvolvido para disponibilização pública em produção.

A utilização do runner em um repositório público exige cuidados adicionais, autorização institucional e controle das alterações executadas.

## 17. Referências

- Django: https://docs.djangoproject.com/
- Django REST Framework: https://www.django-rest-framework.org/
- GitHub Actions: https://docs.github.com/actions
- Pylint: https://pylint.readthedocs.io/
- pre-commit: https://pre-commit.com/
- pytest: https://docs.pytest.org/
- SonarQube Cloud: https://docs.sonarsource.com/sonarqube-cloud/
- Gunicorn: https://docs.gunicorn.org/

## 18. Créditos e licença

Projeto acadêmico desenvolvido para a disciplina de Manutenção de Software da UFERSA.

Projeto utilizado como base:

https://github.com/lisa-ufersa/django-quickproject

A licença original está preservada no arquivo LICENSE.

## 19. Implantação permanente

A aplicação é mantida em execução pelo systemd, independentemente do encerramento dos jobs do GitHub Actions.

Consulte [a configuração do systemd](deploy/README.md).

## Validacao final do CI/CD

Consulte a [documentacao dos cenarios de validacao](docs/validacao-ci-cd.md).

# Validacao final do pipeline CI/CD

## Objetivo

Comprovar o funcionamento da integracao continua,
da implantacao automatica e do bloqueio de deploy
quando existem falhas nas verificacoes obrigatorias.

## Ambiente

- Aplicacao: Django REST Framework.
- CI: GitHub Actions, ubuntu-latest.
- CD: runner self-hosted Linux.
- Servidor: Ubuntu 24.04 LTS.
- Python na CI e no servidor: 3.11.
- Servidor WSGI: Gunicorn.
- Gerenciamento do servico: systemd.
- Porta da aplicacao: 8000.

## Cenario 1 - Implantacao automatica

Commit: 269c4c7
Execucao: CI #37.

A integracao continua e a implantacao foram
concluidas com sucesso.

Os endpoints /api/health/ e /users/ responderam
corretamente, com HTTP 200.

## Cenario 2 - Reimplantacao automatica

Commit: 9c0091b
Execucao: CI #39.

O endpoint de health recebeu um novo campo
identificando a aplicacao.

A alteracao foi disponibilizada automaticamente
no servidor, sem reinicializacao manual.

## Cenario 3 - Bloqueio por falha no Pylint

Commit de falha: 3cd4fd4
Execucao: CI #44.

Foi introduzida uma importacao invalida
intencionalmente no arquivo manage.py.

A analise estatica reprovou o codigo.
A versao implantada permaneceu em 7b6a26c.

O commit 599f1ce restaurou o codigo e permitiu
uma nova implantacao bem-sucedida.

## Cenario 4 - Bloqueio por falha no pytest

Commit de falha: 6a55a41.
Execucao: CI #46.

O codigo esperado de resposta HTTP foi alterado
intencionalmente de 200 para 500 em um teste.

O Pylint foi aprovado, mas o pytest apresentou
uma falha e seis testes aprovados localmente.

A verificacao no servidor confirmou que a versao
implantada permaneceu em 599f1ce, com o servico
ativo e o endpoint de health funcionando.

O teste foi restaurado na finalizacao do projeto.

## Resultados da validacao local final

- Pre-commit: aprovado.
- Pylint: aprovado.
- Pytest: sete testes aprovados.
- Cobertura local: 86%.
- Nenhuma falha nos testes restaurados.

Foi identificado um aviso de depreciacao em uma
dependencia externa, sem impedir os testes.

## Persistencia da aplicacao

A aplicacao utiliza um servico systemd para manter
o Gunicorn em execucao independentemente do runner.

O deploy reinicia exclusivamente o servico
autorizado pela configuracao restrita do sudo.

## Controle da versao implantada

O arquivo .deploy-version registra o commit
implantado apos a verificacao de disponibilidade.

Comandos de verificacao no servidor:

    cat ~/aplicacao/.deploy-version
    systemctl is-active projeto-final-django.service
    curl -i http://127.0.0.1:8000/api/health/
    curl -i http://127.0.0.1:8000/users/

## Rastreabilidade

Repositorio:
https://github.com/jeovapaiva/projeto-final-manutencao

Historico das pipelines:
https://github.com/jeovapaiva/projeto-final-manutencao/actions

As evidencias visuais das execucoes devem
acompanhar o relatorio academico.

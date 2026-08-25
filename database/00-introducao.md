# Introdução

## O que é o Mobi Code

Aplicativo de mobilidade urbana para o transporte coletivo de Londrina. O usuário consulta
linhas, pontos e rotas, guarda locais e favoritos, administra o cartão de transporte com saldo
e recarga, e monta o pedido de passe estudantil.

Frente em Dart/Flutter, backend em Java com Spring Boot, banco em PostgreSQL.

## O que este documento é

A especificação do banco de dados, escrita para quem vai implementar o backend. Ele responde
três perguntas: quais dados existem, como se relacionam e o que cada coluna aceita.

Toda decisão aqui nasce das 55 telas do protótipo do Figma, que são a especificação funcional
do projeto. Onde uma regra aparece, a tela que a sustenta é citada pelo nome.

| Capítulo | Responde |
|---|---|
| 1. Levantamento de dados | Que informação as telas mostram e pedem |
| 2. Modelo conceitual (MER) | Quais entidades existem e como se ligam |
| 3. Modelo lógico (DER) | Que tabelas, chaves e tipos representam isso |
| 4. Dicionário de dados | O que cada coluna aceita, e qual regra a governa |
| 5. Mapa de telas | Que tabelas cada tela lê e grava |

Quem vai codar entidade JPA usa os capítulos 3 e 4. Quem vai escrever endpoint usa o 5.

## Escopo, decidido em 25 de agosto de 2026

O sistema é uma **simulação visual do aplicativo**. Nada atravessa a fronteira do app: não há
integração com a agência de transporte, com o validador do ônibus, nem com gateway de
pagamento. Toda confirmação é local e imediata.

O que isso corta do modelo:

- Nenhum evento vindo do validador do ônibus. O toque no cartão é uma tela, e o débito
  acontece no próprio banco.
- Nenhum estado de pagamento pendente, nenhum identificador de gateway. A recarga nasce
  confirmada.
- Nenhum avaliador de passe estudantil. A solicitação guarda um status que a demonstração
  avança, para as telas de acompanhamento terem o que mostrar.
- Nenhum usuário administrador e nenhum campo de importação externa. A rede de transporte
  (linhas, sentidos, pontos e horários) entra por carga inicial e o aplicativo só lê.

## Os cinco módulos do banco

As 22 tabelas se agrupam assim:

| Módulo | Tabelas | Para quê |
|---|---|---|
| Conta e perfil | `usuario`, `preferencia`, `verificacao` | Cadastro, login, confirmação por código, ajustes do app |
| Cartão e pagamento | `tipo_cartao`, `tarifa`, `cartao`, `movimento_cartao` | Saldo, recarga de valor livre e extrato |
| Passe estudantil | `solicitacao_passe`, `documento_passe`, `solicitacao_linha`, `instituicao`, `responsavel` | Fluxo de quatro etapas até o formulário gerado |
| Rede de transporte | `linha`, `sentido`, `sentido_ponto`, `ponto`, `horario` | Linhas, sentidos, paradas em ordem e tabela de partidas |
| Favoritos e navegação | `local_salvo`, `linha_salva`, `ponto_salvo`, `trajeto`, `perna_trajeto` | Casa e Trabalho, favoritos e histórico de viagens |

## Convenções

- Nomes de tabela e coluna em português, no singular, em `snake_case`, sem acento.
- Chave primária `id` do tipo `BIGSERIAL`, salvo nas tabelas associativas, que usam chave composta.
- Valores fechados (tipos, status, modos) ficam em `VARCHAR` com `CHECK`, e não em tipo `ENUM`
  do PostgreSQL, para mapear direto em `@Enumerated(EnumType.STRING)`.
- Dinheiro em `NUMERIC(8,2)`, nunca em ponto flutuante.
- Coordenadas em `NUMERIC(9,6)`, precisão de cerca de 11 centímetros.
- Documentos (CPF, CEP, celular) guardados só com dígitos, sem máscara, como as telas já pedem.
- Regra que o banco não consegue garantir sozinho aparece marcada como **(app)**, e é
  responsabilidade da camada de serviço.

## Três pontos ainda em aberto

1. Chegada em tempo real do ônibus: não existe fonte ao vivo definida, e o modelo hoje só
   guarda a tabela de horários.
2. Resposta do provedor de pagamento: como o pagamento é externo e a simulação não o executa,
   nada do provedor é armazenado.
3. Carga inicial da rede de transporte: falta definir quem monta e mantém linhas, pontos e
   horários da demonstração.

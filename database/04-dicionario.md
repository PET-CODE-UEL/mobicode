# 4. Dicionário de dados

As 22 tabelas do banco, coluna a coluna. PostgreSQL 16.

Este é o documento de consulta diária do backend. Cada tabela traz coluna, tipo, nulidade,
default e a regra que a sustenta. Onde a regra é da aplicação e não do banco, está marcado
**(app)**.

Legenda de nulidade: `NN` não nulo, `NULL` aceita nulo.

## Domínios usados nos CHECK

| Coluna | Valores aceitos |
|---|---|
| `verificacao.canal` | `SMS`, `EMAIL` |
| `verificacao.finalidade` | `CADASTRO`, `TROCA_SENHA` |
| `cartao.isencao` | `INTEGRAL`, `PARCIAL` (nulo quando não é passe estudantil) |
| `documento_passe.tipo` | `FORMULARIO`, `ID_ALUNO`, `CPF_ALUNO`, `ID_RESPONSAVEL`, `CPF_RESPONSAVEL`, `COMPROVANTE_ENDERECO`, `DECLARACAO_MATRICULA`, `GRADE_CURRICULAR` |
| `tipo_cartao.codigo` | `INTEGRAL`, `ESTUDANTE` |
| `movimento_cartao.tipo` | `RECARGA`, `USO` |
| `solicitacao_passe.tipo` | `SOLICITACAO`, `RENOVACAO` |
| `solicitacao_passe.isencao` | `INTEGRAL`, `PARCIAL` |
| `solicitacao_passe.status` | `RASCUNHO`, `ENVIADA`, `EM_ANALISE`, `APROVADA`, `NEGADA` |
| `sentido.orientacao` | `IDA`, `VOLTA` |
| `horario.tipo_dia` | `UTIL`, `SABADO`, `DOMINGO` |
| `local_salvo.rotulo` | `CASA`, `TRABALHO`, `FAVORITO` |
| `perna_trajeto.modo` | `CAMINHADA`, `ONIBUS`, `BALDEACAO` |
| `preferencia.avatar_mapa` | `SETA`, `MASCOTE` |

---

## 1. usuario

Pessoa cadastrada no app. Origem: `fazer-cadastro-4`, `perfil`, `editar-informacoes`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| nome_completo | VARCHAR(120) | NN | | |
| cpf | CHAR(11) | NN | | UNIQUE, só dígitos, validação de DV **(app)** |
| rg | VARCHAR(20) | NULL | | Pedido só no fluxo do passe, não no cadastro |
| data_nascimento | DATE | NN | | Define se exige responsável no passe **(app)** |
| email | VARCHAR(160) | NN | | UNIQUE, minúsculo. Login aceita email, CPF ou celular (`login`), então os três precisam de índice |
| senha_hash | VARCHAR(72) | NN | | BCrypt. Mínimo de 6 caracteres na origem **(app)** |
| celular | CHAR(11) | NN | | DDD + número, só dígitos |
| cep | CHAR(8) | NN | | Só dígitos |
| endereco | VARCHAR(200) | NN | | Rua, nº, bairro e complemento num campo só |
| foto_url | VARCHAR(300) | NULL | | Foto do perfil |
| email_verificado | BOOLEAN | NN | `false` | |
| celular_verificado | BOOLEAN | NN | `false` | |
| criado_em | TIMESTAMPTZ | NN | `now()` | |
| atualizado_em | TIMESTAMPTZ | NN | `now()` | Atualizado por trigger |

Índices: `UNIQUE(cpf)`, `UNIQUE(email)`.

## 2. preferencia

Configurações do app, uma linha por usuário. Origem: `perfil`, `reorganizar-home`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| usuario_id | BIGINT | NN | | PK e FK para `usuario`, `ON DELETE CASCADE` |
| notificacoes | BOOLEAN | NN | `true` | |
| modo_escuro | BOOLEAN | NN | `false` | |
| avatar_mapa | VARCHAR(10) | NN | `'SETA'` | CHECK no domínio |
| reduzir_animacoes | BOOLEAN | NN | `false` | |
| ordem_home | JSONB | NN | ver abaixo | Ordem **e visibilidade** dos blocos da home |

A tela `reorganizar-home` arrasta os blocos e tem um olho para esconder cada um, então o JSON
guarda os dois: `[{"bloco":"cartao","visivel":true}, {"bloco":"locais","visivel":true},
{"bloco":"pontos","visivel":false}]`.

## 3. verificacao

Código de confirmação de celular e email. Origem: `confirmar-codigo`, `reenvio-email`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| usuario_id | BIGINT | NN | | FK `usuario`, `ON DELETE CASCADE` |
| canal | VARCHAR(10) | NN | | CHECK no domínio |
| finalidade | VARCHAR(12) | NN | `'CADASTRO'` | CHECK no domínio. Troca de senha usa o mesmo mecanismo (`editar-informacoes-2`) |
| codigo | VARCHAR(64) | NN | | 6 dígitos nos dois canais ("código de seis números"), ou token do link de email |
| expira_em | TIMESTAMPTZ | NN | | 15 min após a criação **(app)** |
| usado_em | TIMESTAMPTZ | NULL | | Preenchido na confirmação |
| tentativas | SMALLINT | NN | `0` | Bloqueia em 5 **(app)**, tela `codigo-cel-erro` |
| criado_em | TIMESTAMPTZ | NN | `now()` | |

Índice: `(usuario_id, canal, finalidade)` entre os não usados.

## 4. tipo_cartao

Categoria tarifária. Tabela de domínio, populada por seed.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| codigo | VARCHAR(20) | NN | | UNIQUE, CHECK no domínio |
| nome | VARCHAR(40) | NN | | "Integral", "Estudante" |

## 5. tarifa

Preço da passagem por tipo de cartão, com vigência. Origem: `cartao-recarga`, `historico`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| tipo_cartao_id | BIGINT | NN | | FK `tipo_cartao` |
| valor | NUMERIC(8,2) | NN | | `CHECK (valor > 0)` |
| vigente_de | DATE | NN | | |
| vigente_ate | DATE | NULL | | Nulo é a tarifa em vigor |

Regra: não pode haver dois períodos sobrepostos para o mesmo tipo. `EXCLUDE USING gist` com
`daterange`, ou validação **(app)** se preferirem simplicidade.

## 6. cartao

Cartão de transporte do usuário. Origem: `home`, `aba-cartao`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| usuario_id | BIGINT | NN | | FK `usuario` |
| tipo_cartao_id | BIGINT | NN | | FK `tipo_cartao` |
| numero | CHAR(6) | NN | | UNIQUE, o "Nº do cartão 384756" da tela |
| cidade | VARCHAR(60) | NN | `'Londrina'` | Aparece impresso no cartão |
| saldo_reais | NUMERIC(8,2) | NN | `0` | `CHECK (saldo_reais >= 0)`. Derivado, ver `vw_saldo_cartao` |
| isencao | VARCHAR(10) | NULL | | CHECK no domínio. É o "ESCOLAR SISTEMA 50%" estampado no cartão virtual (`cartao-usando`). Preenchido quando um passe é aprovado |
| principal | BOOLEAN | NN | `false` | O que abre primeiro na home |
| ativo | BOOLEAN | NN | `true` | |
| criado_em | TIMESTAMPTZ | NN | `now()` | |

Regras: um único cartão principal por usuário (índice parcial `UNIQUE(usuario_id) WHERE principal`).
Créditos exibidos na tela são `piso(saldo_reais / tarifa vigente do tipo)` **(app)**.

## 7. movimento_cartao

Extrato do cartão. Recarga entra positiva, uso entra negativo.
Origem: `historico`, `cartao-recarga`, `cartao-usando`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| cartao_id | BIGINT | NN | | FK `cartao` |
| tipo | VARCHAR(10) | NN | | CHECK no domínio |
| valor | NUMERIC(8,2) | NN | | `CHECK (tipo='RECARGA' AND valor > 0 OR tipo='USO' AND valor < 0)` |
| tarifa_aplicada | NUMERIC(8,2) | NN | | Tarifa vigente copiada no momento do movimento |
| creditos_equivalentes | SMALLINT | NN | gerada | `GENERATED ALWAYS AS (floor(abs(valor)/tarifa_aplicada)) STORED`. É o "10 créditos" do extrato, calculado pelo banco |
| linha_id | BIGINT | NULL | | FK `linha`. Preenchido só quando `tipo='USO'` |
| ocorrido_em | TIMESTAMPTZ | NN | `now()` | |

Índice: `(cartao_id, ocorrido_em DESC)`, que é a ordenação do histórico.
Regra: inserir movimento e atualizar `cartao.saldo_reais` na mesma transação **(app)**.

## 8. instituicao

Escola ou faculdade declarada no passe. Origem: `solicitar-passe-03`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| nome | VARCHAR(160) | NN | | UNIQUE |

## 9. responsavel

Responsável legal do aluno menor de idade. Origem: `solicitar-passe-02`, `editar-informacoes`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| nome_completo | VARCHAR(120) | NN | | |
| cpf | CHAR(11) | NN | | UNIQUE |
| rg | VARCHAR(20) | NULL | | |
| data_nascimento | DATE | NN | | |
| telefone | CHAR(11) | NN | | |
| cep | CHAR(8) | NN | | |
| endereco | VARCHAR(200) | NN | | |

## 10. solicitacao_passe

Pedido de passe estudantil, de solicitação ou de renovação.
Origem: `solicitar-passe-01` a `06`, `renovar-passe-01` a `06`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| usuario_id | BIGINT | NN | | FK `usuario` |
| instituicao_id | BIGINT | NN | | FK `instituicao` |
| responsavel_id | BIGINT | NULL | | FK `responsavel`. Obrigatório se o aluno é menor de 18 **(app)**, conforme `popup-pais-responsaveis` |
| cartao_id | BIGINT | NULL | | FK `cartao`. A renovação mostra "Nº do Cartão Transporte" (`renovar-passe-03`); a primeira solicitação ainda não tem cartão |
| tipo | VARCHAR(15) | NN | | CHECK no domínio |
| isencao | VARCHAR(10) | NN | | CHECK no domínio. Integral 100%, Parcial 50% |
| status | VARCHAR(12) | NN | `'RASCUNHO'` | CHECK no domínio. Avança pela demo, sem avaliador |
| etapa | SMALLINT | NN | `1` | `CHECK (etapa BETWEEN 1 AND 4)`, a barra de progresso da tela |
| formulario_url | VARCHAR(300) | NULL | | PDF gerado no fim do fluxo |
| criado_em | TIMESTAMPTZ | NN | `now()` | |
| atualizado_em | TIMESTAMPTZ | NN | `now()` | |

## 11. documento_passe

Arquivos anexados à solicitação. Origem: `renovar-passe-01`, `solicitar-passe-04`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| solicitacao_id | BIGINT | NN | | FK `solicitacao_passe`, `ON DELETE CASCADE` |
| tipo | VARCHAR(24) | NN | | CHECK no domínio, 8 tipos |
| arquivo_url | VARCHAR(300) | NN | | PDF ou imagem escaneada |
| enviado_em | TIMESTAMPTZ | NN | `now()` | |

Regras: um documento por tipo na mesma solicitação, `UNIQUE(solicitacao_id, tipo)`.
`CPF_ALUNO` e `CPF_RESPONSAVEL` podem não existir, porque a tela tem a opção "Já consta no
documento". A lista completa exigida está em `solicitar-passe-01` **(app)**.

## 12. solicitacao_linha

Linhas declaradas como necessárias na solicitação. Origem: `solicitar-passe-03`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| solicitacao_id | BIGINT | NN | | PK e FK `solicitacao_passe`, `ON DELETE CASCADE` |
| linha_id | BIGINT | NN | | PK e FK `linha` |

Regra: no máximo 4 linhas por solicitação **(app)**, pelo texto "digite até 4".

## 13. linha

Linha de ônibus. Origem: `linhas`, `linha-detalhe`, `home`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| codigo | VARCHAR(6) | NN | | UNIQUE, "123", "1020". Texto, não número, porque pode ter letra |
| nome | VARCHAR(80) | NN | | "Jardim Santa Marta" |
| cor_hex | CHAR(7) | NULL | | Cor do badge da linha |

## 14. sentido

Direção da linha. Origem: `linha-detalhe`, o seletor "Terminal Central/Via Av. Brasil".

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| linha_id | BIGINT | NN | | FK `linha`, `ON DELETE CASCADE` |
| descricao | VARCHAR(120) | NN | | UNIQUE junto com `linha_id` |
| orientacao | VARCHAR(6) | NN | | CHECK no domínio |

## 15. ponto

Parada de ônibus. Origem: `pontos`, `ponto-detalhe`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| nome | VARCHAR(120) | NN | | "Rua Mato Grosso, 105", "Terminal Central" |
| endereco | VARCHAR(200) | NULL | | |
| latitude | NUMERIC(9,6) | NN | | `CHECK (latitude BETWEEN -90 AND 90)` |
| longitude | NUMERIC(9,6) | NN | | `CHECK (longitude BETWEEN -180 AND 180)` |
| cidade | VARCHAR(60) | NN | `'Londrina'` | |
| uf | CHAR(2) | NN | `'PR'` | |

## 16. sentido_ponto

Sequência de paradas de um sentido, com o deslocamento em minutos.
Origem: `linha-detalhe` (6:22, 6:25, 6:27).

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| sentido_id | BIGINT | NN | | PK e FK `sentido`, `ON DELETE CASCADE` |
| ordem | SMALLINT | NN | | PK. Posição da parada, começando em 1 |
| ponto_id | BIGINT | NN | | FK `ponto` |
| minutos_do_inicio | SMALLINT | NN | | `CHECK (minutos_do_inicio >= 0)`. Somado à partida do `horario` |

A PK usa `ordem` e não `ponto_id` porque um sentido circular pode passar duas vezes na mesma parada.

## 17. horario

Partidas do sentido, por tipo de dia. Origem: `linha-detalhe`, `rota-detalhes`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| sentido_id | BIGINT | NN | | FK `sentido`, `ON DELETE CASCADE` |
| partida | TIME | NN | | Horário de saída da primeira parada |
| tipo_dia | VARCHAR(8) | NN | | CHECK no domínio |

Índice: `UNIQUE(sentido_id, tipo_dia, partida)`.

## 18. local_salvo

Casa, Trabalho e favoritos do usuário. Origem: `locais-salvos`, `adicionar-local`, `home`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| usuario_id | BIGINT | NN | | FK `usuario`, `ON DELETE CASCADE` |
| rotulo | VARCHAR(10) | NN | | CHECK no domínio |
| nome | VARCHAR(120) | NN | | "Shopping Cidade Londres" |
| endereco | VARCHAR(200) | NN | | Guardado mesmo quando há `ponto_id` |
| latitude | NUMERIC(9,6) | NULL | | |
| longitude | NUMERIC(9,6) | NULL | | |
| ponto_id | BIGINT | NULL | | FK `ponto`, quando o local é uma parada de verdade |
| ordem | SMALLINT | NN | `0` | Ordem na lista |

Regra: no máximo um `CASA` e um `TRABALHO` por usuário (índices parciais UNIQUE).

## 19. linha_salva

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| usuario_id | BIGINT | NN | | PK e FK `usuario`, `ON DELETE CASCADE` |
| linha_id | BIGINT | NN | | PK e FK `linha`, `ON DELETE CASCADE` |
| criado_em | TIMESTAMPTZ | NN | `now()` | Ordena a lista "Linhas salvas" |

## 20. ponto_salvo

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| usuario_id | BIGINT | NN | | PK e FK `usuario`, `ON DELETE CASCADE` |
| ponto_id | BIGINT | NN | | PK e FK `ponto`, `ON DELETE CASCADE` |
| criado_em | TIMESTAMPTZ | NN | `now()` | |

## 21. trajeto

Viagem que o usuário percorreu. Origem: `rota-detalhes`, `rota-indo`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| id | BIGSERIAL | NN | | PK |
| usuario_id | BIGINT | NN | | FK `usuario`, `ON DELETE CASCADE` |
| origem_nome | VARCHAR(120) | NN | | "Casa" |
| origem_lat | NUMERIC(9,6) | NULL | | |
| origem_lon | NUMERIC(9,6) | NULL | | |
| destino_nome | VARCHAR(120) | NN | | "Trabalho" |
| destino_lat | NUMERIC(9,6) | NULL | | |
| destino_lon | NUMERIC(9,6) | NULL | | |
| duracao_min | SMALLINT | NULL | | Soma das pernas |
| iniciado_em | TIMESTAMPTZ | NN | `now()` | |
| concluido_em | TIMESTAMPTZ | NULL | | Nulo enquanto a viagem está em andamento |

## 22. perna_trajeto

Trecho do trajeto: caminhada, ônibus ou baldeação. Origem: `rota-detalhes`.

| Coluna | Tipo | Nulo | Default | Regra |
|---|---|---|---|---|
| trajeto_id | BIGINT | NN | | PK e FK `trajeto`, `ON DELETE CASCADE` |
| ordem | SMALLINT | NN | | PK, começando em 1 |
| modo | VARCHAR(12) | NN | | CHECK no domínio |
| sentido_id | BIGINT | NULL | | FK `sentido`. Nulo quando é caminhada |
| ponto_embarque_id | BIGINT | NULL | | FK `ponto` |
| ponto_desembarque_id | BIGINT | NULL | | FK `ponto` |
| distancia_m | INTEGER | NULL | | "Ande 70m", usado na caminhada |
| duracao_min | SMALLINT | NN | | "Cerca de 1min" |
| paradas | SMALLINT | NULL | | "Viaje 12 paradas", só no modo ônibus |

Regra: `modo='ONIBUS'` exige `sentido_id` preenchido **(app)**.

---

## Views auxiliares

| View | Serve para |
|---|---|
| `vw_saldo_cartao` | Confere `cartao.saldo_reais` contra a soma de `movimento_cartao.valor` |
| `vw_creditos_cartao` | Saldo convertido em créditos pela tarifa vigente, que é o número da home |
| `vw_proximas_partidas` | Junta `horario` e `sentido_ponto` para dar o horário previsto por parada |

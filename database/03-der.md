# 3. Modelo lógico (DER)

Traduz o modelo conceitual em tabelas, chaves e tipos.
Alvo: PostgreSQL 16, com JPA e Hibernate no backend Spring Boot.

**22 tabelas.** Vieram das 17 entidades do MER mais as associativas `linha_salva`,
`ponto_salvo`, `solicitacao_linha`, `sentido_ponto` e a tabela fraca `perna_trajeto`.

## Convenções

- Nomes de tabela no singular e em snake_case, sem acento.
- Chave primária sempre `id BIGSERIAL`, exceto associativas puras, que usam chave composta.
- Enum como `VARCHAR` com `CHECK`, e não como `CREATE TYPE`. Motivo: `@Enumerated(EnumType.STRING)`
  mapeia direto, e adicionar valor novo não exige migration de tipo.
- Dinheiro em `NUMERIC(8,2)`, nunca `FLOAT`.
- Coordenadas em `NUMERIC(9,6)` (precisão de 11 cm). PostGIS não entra: nenhuma tela faz
  consulta espacial de verdade, os mapas são imagem.
- Nos blocos do diagrama, coluna marcada `PK` que é chave composta também é FK. O Mermaid não
  desenha as duas marcas juntas de forma portável, então a tabela de resolução dos N:N abaixo
  diz quais são.
- Toda tabela com dado do usuário tem `criado_em TIMESTAMPTZ NOT NULL DEFAULT now()`.
- Documento (CPF, CEP, celular) guardado **só com dígitos**, sem máscara. A tela de cadastro
  já pede assim ("CPF sem ponto ou traço").

## Esquema relacional

Notação textual do modelo relacional. Chave primária entre `_underscores_`, chave estrangeira
com `*`. Mesma informação do diagrama, mais rápida de conferir.

```
usuario(_id_, nome_completo, cpf, rg, data_nascimento, email, senha_hash,
        celular, cep, endereco, foto_url, email_verificado, celular_verificado,
        criado_em, atualizado_em)

preferencia(_usuario_id*_, notificacoes, modo_escuro, avatar_mapa,
            reduzir_animacoes, ordem_home)
    usuario_id* referencia usuario(_id_)

verificacao(_id_, usuario_id*, canal, finalidade, codigo, expira_em, usado_em,
            tentativas, criado_em)
    usuario_id* referencia usuario(_id_)

tipo_cartao(_id_, codigo, nome)

tarifa(_id_, tipo_cartao_id*, valor, vigente_de, vigente_ate)
    tipo_cartao_id* referencia tipo_cartao(_id_)

cartao(_id_, usuario_id*, tipo_cartao_id*, numero, cidade, saldo_reais, isencao,
       principal, ativo, criado_em)
    usuario_id* referencia usuario(_id_)
    tipo_cartao_id* referencia tipo_cartao(_id_)

movimento_cartao(_id_, cartao_id*, tipo, valor, tarifa_aplicada,
                 creditos_equivalentes, linha_id*, ocorrido_em)
    cartao_id* referencia cartao(_id_)
    linha_id* referencia linha(_id_)

instituicao(_id_, nome)

responsavel(_id_, nome_completo, cpf, rg, data_nascimento, telefone, cep, endereco)

solicitacao_passe(_id_, usuario_id*, instituicao_id*, responsavel_id*, cartao_id*,
                  tipo, isencao, status, etapa, formulario_url, criado_em, atualizado_em)
    usuario_id* referencia usuario(_id_)
    instituicao_id* referencia instituicao(_id_)
    responsavel_id* referencia responsavel(_id_)
    cartao_id* referencia cartao(_id_)

documento_passe(_id_, solicitacao_id*, tipo, arquivo_url, enviado_em)
    solicitacao_id* referencia solicitacao_passe(_id_)

solicitacao_linha(_solicitacao_id*_, _linha_id*_)
    solicitacao_id* referencia solicitacao_passe(_id_)
    linha_id* referencia linha(_id_)

linha(_id_, codigo, nome, cor_hex)

sentido(_id_, linha_id*, descricao, orientacao)
    linha_id* referencia linha(_id_)

ponto(_id_, nome, endereco, latitude, longitude, cidade, uf)

sentido_ponto(_sentido_id*_, _ordem_, ponto_id*, minutos_do_inicio)
    sentido_id* referencia sentido(_id_)
    ponto_id* referencia ponto(_id_)

horario(_id_, sentido_id*, partida, tipo_dia)
    sentido_id* referencia sentido(_id_)

local_salvo(_id_, usuario_id*, rotulo, nome, endereco, latitude, longitude,
            ponto_id*, ordem)
    usuario_id* referencia usuario(_id_)
    ponto_id* referencia ponto(_id_)

linha_salva(_usuario_id*_, _linha_id*_, criado_em)
    usuario_id* referencia usuario(_id_)
    linha_id* referencia linha(_id_)

ponto_salvo(_usuario_id*_, _ponto_id*_, criado_em)
    usuario_id* referencia usuario(_id_)
    ponto_id* referencia ponto(_id_)

trajeto(_id_, usuario_id*, origem_nome, origem_lat, origem_lon, destino_nome,
        destino_lat, destino_lon, duracao_min, iniciado_em, concluido_em)
    usuario_id* referencia usuario(_id_)

perna_trajeto(_trajeto_id*_, _ordem_, modo, sentido_id*, ponto_embarque_id*,
              ponto_desembarque_id*, distancia_m, duracao_min, paradas)
    trajeto_id* referencia trajeto(_id_)
    sentido_id* referencia sentido(_id_)
    ponto_embarque_id* referencia ponto(_id_)
    ponto_desembarque_id* referencia ponto(_id_)
```

## Diagrama 1, conta e perfil

```mermaid
erDiagram
    usuario ||--o| preferencia : ""
    usuario ||--o{ verificacao : ""
    usuario ||--o{ local_salvo : ""
    usuario ||--o{ linha_salva : ""
    usuario ||--o{ ponto_salvo : ""
```

## Diagrama 2, cartão e passe estudantil

```mermaid
erDiagram
    tipo_cartao ||--o{ cartao : ""
    tipo_cartao ||--o{ tarifa : ""
    cartao ||--o{ movimento_cartao : ""
    cartao ||--o{ solicitacao_passe : ""
    instituicao ||--o{ solicitacao_passe : ""
    responsavel ||--o{ solicitacao_passe : ""
    solicitacao_passe ||--o{ documento_passe : ""
    solicitacao_passe ||--|{ solicitacao_linha : ""
```

## Diagrama 3, rede de transporte e trajetos

```mermaid
erDiagram
    linha ||--|{ sentido : ""
    sentido ||--|{ sentido_ponto : ""
    sentido ||--o{ horario : ""
    ponto ||--o{ sentido_ponto : ""
    trajeto ||--|{ perna_trajeto : ""
    sentido ||--o{ perna_trajeto : ""
    ponto ||--o{ perna_trajeto : ""
```

Os diagramas mostram estrutura e cardinalidade. As colunas de cada tabela ficam no esquema
relacional acima e no dicionário de dados, no capítulo 4, porque caixas com 15 atributos viram
letra de 1,4 mm no papel e ninguem le.

Os diagramas foram separados por assunto pelo mesmo motivo. As chaves
estrangeiras que cruzam grupos (`movimento_cartao.linha_id`, `solicitacao_linha.linha_id`,
`local_salvo.ponto_id`, `linha_salva.linha_id`, `ponto_salvo.ponto_id`) estao no esquema
relacional acima.

## Como cada N:N foi resolvido

| N:N do MER | Vira | Por quê |
|---|---|---|
| usuário favorita linha | `linha_salva`, PK (usuario_id, linha_id) | Associativa pura, sem atributo |
| usuário favorita ponto | `ponto_salvo`, PK (usuario_id, ponto_id) | Associativa pura |
| solicitação necessita linha | `solicitacao_linha`, PK (solicitacao_id, linha_id) | Associativa pura, teto de 4 validado na aplicação |
| sentido para em ponto | `sentido_ponto`, PK (sentido_id, ordem) | Tem atributo próprio. A PK usa a ordem, e não o ponto, porque a mesma parada pode aparecer duas vezes num sentido circular |

`solicitacao anexa documento` é 1:N, não N:N, então virou a tabela `documento_passe` com chave
própria, e não uma associativa.

## Decisões de modelagem que merecem discussão

1. **O saldo é em dinheiro, não em créditos** (`cartao.saldo_reais NUMERIC(8,2)`). O valor
   recarregado não é múltiplo da tarifa: dá para pôr R$ 50,00 num cartão cuja passagem custa
   R$ 6,25 e sobrar R$ 5,00. "10 créditos" na home é número **derivado**, não coluna:
   `piso(saldo_reais / tarifa vigente do tipo do cartão)`. A tela de recarga continua
   escolhendo créditos com +/-, mas isso é atalho de interface: a recarga aceita valor livre e o
   que vai para o banco é sempre reais.
2. **`cartao.saldo_reais` é redundante** em relação à soma de `movimento_cartao.valor`.
   Mantive a coluna porque a home soma o saldo de vários cartões a cada abertura. Ela só muda
   dentro da mesma transação que insere o movimento, e a view `vw_saldo_cartao`, descrita no
   capítulo 4, serve para conferir divergência.
3. **`movimento_cartao.valor` guarda sinal**: positivo na recarga, negativo no uso.
   `tarifa_aplicada` é a tarifa vigente copiada no momento do movimento, porque as telas mostram
   R$ 6,75 e R$ 6,50 para o mesmo cartão em datas diferentes, e o extrato antigo precisa manter
   o valor da época. O "Histórico de compras" da tela é `WHERE tipo = 'RECARGA'`.
4. **`sentido_ponto.minutos_do_inicio`** em vez de horário absoluto por parada. A tela mostra
   6:22, 6:25, 6:27 numa viagem: isso é a partida de `horario` mais o deslocamento da parada.
   Guardar horário absoluto por parada multiplicaria as linhas por cada partida do dia.
5. **`responsavel` é tabela separada**, não colunas dentro de `solicitacao_passe`. O mesmo
   responsável pode aparecer em renovações de anos diferentes e em mais de um filho.
6. **`local_salvo` guarda o endereço mesmo quando aponta para um ponto.** Duplicação
   intencional: o rótulo "Casa" tem endereço próprio, e o vínculo com a parada é opcional.
7. **`preferencia.ordem_home` é JSONB.** A tela "Organizar página inicial" reordena blocos, e
   uma tabela só para isso não paga o custo numa demo.

## Normalização

Tudo em 3FN, com duas exceções conscientes, ambas justificadas acima: `cartao.saldo_reais`
(derivado) e `movimento_cartao.preco_unitario` (cópia histórica, que na verdade não é violação,
porque o preço da compra é um fato do momento, não um espelho do preço atual).

`usuario.endereco` fica como texto único, sem tabela de logradouro, bairro e cidade. A tela de
cadastro pede "Endereço (Rua, nº, bairro, complementos)" num campo só, então normalizar aqui
criaria trabalho de parsing que nenhuma tela usa.

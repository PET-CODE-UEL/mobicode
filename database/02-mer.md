# 2. Modelo conceitual (MER)

Entidades, relacionamentos e cardinalidade, sem chave, tipo
ou tabela associativa. Os N:M aparecem como N:M mesmo, e só são resolvidos no modelo lógico,
no capítulo 3.

## Diagrama, conta e cartão

```mermaid
erDiagram
    USUARIO ||--o| PREFERENCIA : configura
    USUARIO ||--o{ VERIFICACAO : recebe
    USUARIO ||--o{ CARTAO : possui
    TIPO_CARTAO ||--o{ CARTAO : classifica
    TIPO_CARTAO ||--o{ TARIFA : tem_vigencia
    CARTAO ||--o{ MOVIMENTO : registra
    LINHA ||--o{ MOVIMENTO : ocorre_em
```

## Diagrama, passe estudantil

```mermaid
erDiagram
    USUARIO ||--o{ SOLICITACAO_PASSE : abre
    CARTAO ||--o{ SOLICITACAO_PASSE : renova
    SOLICITACAO_PASSE }o--|| INSTITUICAO : declara
    SOLICITACAO_PASSE }o--o| RESPONSAVEL : exige
    SOLICITACAO_PASSE ||--o{ DOCUMENTO : anexa
    SOLICITACAO_PASSE }o--o{ LINHA : necessita
```

## Diagrama, rede de transporte e navegação

```mermaid
erDiagram
    LINHA ||--|{ SENTIDO : tem
    SENTIDO }o--o{ PONTO : para_em
    SENTIDO ||--o{ HORARIO : parte_as
    USUARIO }o--o{ LINHA : favorita
    USUARIO }o--o{ PONTO : favorita
    USUARIO ||--o{ LOCAL_SALVO : salva
    USUARIO ||--o{ TRAJETO : percorre
    LOCAL_SALVO }o--o| PONTO : referencia
    TRAJETO ||--|{ PERNA : composto_por
    PERNA }o--o| SENTIDO : usa
    PERNA }o--o| PONTO : embarca_em
```

17 entidades em três diagramas, divididas por assunto para o desenho caber legível na página.
`USUARIO`, `CARTAO`, `LINHA` e `PONTO` aparecem em mais de um, e são sempre a mesma entidade.

## Relacionamentos

Duas informações diferentes, em colunas separadas:

- **Cardinalidade** é o tipo do relacionamento: **1:1**, **1:N** (lido como "um para muitos",
  N:1 é o mesmo visto do outro lado) ou **N:M**.
- **Participação** diz se a ligação é obrigatória ou opcional, e de que lado. Na notação de
  Chen isso é a cardinalidade mínima, o primeiro número de um par como `(0,1)`: zero significa
  que pode não existir nenhum, um significa que precisa existir.

| Relacionamento | Cardinalidade | Participação | Motivo, e a tela que mostra |
|---|---|---|---|
| usuário configura preferência | 1:1 | Opcional do lado do usuário: a linha nasce no primeiro acesso | Um bloco de configurações por usuário (perfil) |
| usuário recebe verificação | 1:N | Opcional: só existe durante o cadastro ou a troca de senha | Celular por SMS e email, com reenvio (confirmar-codigo, reenvio-email) |
| usuário possui cartão | 1:N | Opcional: dá para usar o app sem cartão | A home mostra "1 de 2" e "+6 créditos em outros cartões" |
| tipo classifica cartão | 1:N | Obrigatória: todo cartão tem um tipo | Integral e Estudante (aba-cartao) |
| tipo tem tarifa | 1:N | Obrigatória dos dois lados: todo tipo tem ao menos uma tarifa | O preço do crédito muda no tempo, R$ 6,75 e R$ 6,50 aparecem nas telas |
| cartão registra movimento | 1:N | Opcional: cartão novo tem extrato vazio | Recarga soma, uso subtrai, e o saldo é a soma dos movimentos |
| linha ocorre em movimento | 1:N | Opcional: recarga não tem linha | Só o uso no ônibus sabe em que linha aconteceu |
| usuário abre solicitação de passe | 1:N | Opcional: a maioria dos usuários não é estudante | Solicitação e renovação, uma por período letivo |
| cartão renova solicitação | 1:N | Opcional: a primeira solicitação ainda não tem cartão | A renovação mostra "Nº do Cartão Transporte 123456" (renovar-passe-03) |
| solicitação declara instituição | N:1 | Obrigatória: não existe pedido sem escola | Nome da instituição na terceira etapa do fluxo |
| solicitação exige responsável | N:1 | Opcional: só quando o aluno é menor de 18 | popup-pais-responsaveis |
| solicitação anexa documento | 1:N | Opcional: os arquivos chegam aos poucos | A etapa "Enviar documentos" pede 8 tipos (renovar-passe-01) |
| solicitação necessita linha | N:M | Obrigatória do lado da solicitação, no máximo 4 | "Linhas de ônibus necessárias, digite até 4" |
| linha tem sentido | 1:N | Obrigatória dos dois lados: toda linha tem ida e volta | "Terminal Central/Via Av. Brasil" (linha-detalhe) |
| sentido para em ponto | N:M | Obrigatória do lado do sentido, que tem ao menos uma parada | A ordem da parada e o horário previsto pertencem ao par, não ao ponto |
| sentido parte às | 1:N | Opcional: linha sem tabela de horário cadastrada | Partidas por tipo de dia |
| usuário favorita linha | N:M | Opcional dos dois lados | Linhas salvas na home |
| usuário favorita ponto | N:M | Opcional dos dois lados | Pontos salvos na home |
| usuário salva local | 1:N | Opcional | Casa, Trabalho e favoritos (locais-salvos) |
| local referencia ponto | N:1 | Opcional: o local pode ser endereço livre | "Casa, Rua das Azaleias 121" não é parada, "Terminal Central" é |
| usuário percorre trajeto | 1:N | Opcional | Histórico de viagens |
| trajeto composto por perna | 1:N | Obrigatória dos dois lados: trajeto tem ao menos um trecho | Caminhada, ônibus e baldeação (rota-detalhes) |
| perna usa sentido | N:1 | Opcional: perna de caminhada não tem linha | rota-detalhes |

## Pontos de atenção para o DER

- **Sentido para em ponto** carrega atributo próprio (ordem da parada e horário previsto),
  então vira tabela com dado, não só um par de chaves.
- **Movimento** unifica o que eram recarga e uso: mesma tabela, com tipo, quantidade de
  créditos com sinal e valor pago nulo quando é uso. Assim o saldo do cartão é derivável e o
  "Histórico de compras" da tela é um filtro por tipo.
- **Solicitação necessita linha** tem teto de 4 pela regra da tela. Restrição de aplicação,
  não de banco, e fica registrada no dicionário de dados.
- **Documento** é entidade própria, e não colunas na solicitação: são 7 tipos de arquivo
  (formulário, identidade e CPF do aluno, identidade e CPF do responsável, comprovante de
  endereço, declaração de matrícula, grade curricular), cada um enviado em momento diferente.
- **Local salvo** aponta para ponto de forma opcional: "Casa, Rua das Azaleias 121" é
  endereço livre, "Terminal Central" é uma parada de verdade.

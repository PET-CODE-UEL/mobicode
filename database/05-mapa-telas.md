# 5. Mapa de telas

Liga cada uma das 55 telas do protótipo às tabelas que ela usa.

Serve para o backend saber o que cada endpoint precisa devolver e o que grava.
**Lê** é consulta, **Grava** é escrita. Telas sem coluna Grava são só leitura.

Onde aparece "variação de", a tela é outro estado visual da mesma tela (erro, campo
preenchido, popup aberto) e usa exatamente os mesmos dados.

## Entrada e cadastro (15 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `login` | Email, CPF ou celular, senha, e "Usar sem login" | `usuario` | |
| `login-2` | Variação de `login`, campos vazios | `usuario` | |
| `login-3` | Variação de `login`, estado de erro | `usuario` | |
| `fazer-cadastro` | Escolha entre confirmar por email ou por celular | | |
| `fazer-cadastro-2` a `-3` | Variação do formulário, campos em foco | | |
| `fazer-cadastro-4` | Formulário completo: nome, CPF, nascimento, email, senha, celular, CEP, endereço | | `usuario` |
| `fazer-cadastro-5` a `-8` | Variações do mesmo formulário e da escolha de canal | | `usuario` |
| `confirmar-codigo` | Código de 6 dígitos enviado ao celular | `verificacao` | `verificacao` |
| `codigo-cel-certio` | Código aceito | `verificacao` | `usuario`, `verificacao` |
| `codigo-cel-erro` | Código recusado, conta tentativa | `verificacao` | `verificacao` |
| `popup pais responsaveis` | Aviso de que menor de 18 precisa de responsável | `usuario` | |
| `popup sucesso` | Cadastro concluído | | |

Regra que atravessa este bloco: a idade em `usuario.data_nascimento` decide se o fluxo pede
responsável. O código de verificação vale 6 dígitos e expira, ver `verificacao`.

## Home e navegação (3 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `Home` | Saudação, busca, atalhos Casa e Trabalho, cartão com saldo, linhas salvas, pontos salvos | `usuario`, `preferencia`, `cartao`, `tarifa`, `local_salvo`, `linha_salva`, `linha`, `ponto_salvo`, `ponto`, `sentido_ponto` | |
| `reorganizar-home` | Arrasta e esconde os blocos da home | `preferencia` | `preferencia` |
| `perfil` | Foto, nome, email, ajustes do app e ajuda | `usuario`, `preferencia` | `preferencia` |

O número de créditos da home não sai de coluna nenhuma: é `piso(cartao.saldo_reais / tarifa
vigente)`, a view `vw_creditos_cartao`. A distância até o ponto ("200m") é calculada no
servidor a partir de `ponto.latitude` e `ponto.longitude`.

## Cartão e recarga (8 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `aba-cartão` | Cartão, saldo, dados do titular, botões de recarga e histórico | `cartao`, `tipo_cartao`, `tarifa`, `usuario` | |
| `aba-cartão-sem-login` | Mesma tela bloqueada, sem sessão | | |
| `cartão-recarga` | Escolhe cartão, quantidade e valor a pagar | `cartao`, `tarifa` | |
| `popup pagamento` | Aviso de redirecionamento para fora do app | | |
| `cartão-usando` | Cartão virtual com foto, nome, número e a isenção estampada | `cartao`, `usuario` | `movimento_cartao`, `cartao` |
| `popup NFC` | Pede para ligar o NFC do aparelho | | |
| `histórico` | Extrato filtrável por período e tipo, com exportação em PDF | `movimento_cartao`, `cartao` | |

A recarga aceita valor livre e grava um `movimento_cartao` do tipo `RECARGA`, atualizando
`cartao.saldo_reais` na mesma transação. O uso no ônibus grava um `USO`, com valor negativo.

## Passe estudantil (14 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `solicitar-passe 01` | Como funciona e lista de documentos necessários | | |
| `solicitar-passe 02` | Revisão dos dados do aluno e do responsável | `usuario`, `responsavel` | |
| `solicitar-passe 03` | Instituição, tipo de isenção e até 4 linhas | `linha` | `instituicao`, `solicitacao_passe`, `solicitacao_linha` |
| `solicitar-passe 04` | Envio dos documentos | `documento_passe` | `documento_passe` |
| `solicitar-passe 05` | Revisão final antes de gerar o formulário | `solicitacao_passe`, `usuario`, `responsavel`, `instituicao`, `linha` | |
| `solicitar-passe 06` | Formulário gerado, com baixar e ver prévia | `solicitacao_passe` | `solicitacao_passe` |
| `renovar-passe 01` | Envio de documentos da renovação | `documento_passe` | `documento_passe` |
| `renovar-passe 02` | Dados do aluno e do responsável | `usuario`, `responsavel` | `responsavel` |
| `renovar-passe 03` | Mesma revisão, com número do cartão e isenção atual | `usuario`, `responsavel`, `cartao` | |
| `renovar-passe 04` | Instituição, isenção e linhas | `linha` | `solicitacao_passe`, `solicitacao_linha` |
| `renovar-passe 05` | Revisão completa | `solicitacao_passe` e as tabelas ligadas | |
| `renovar-passe 06` | Formulário gerado | `solicitacao_passe` | `solicitacao_passe` |

A renovação difere da solicitação em dois pontos de banco: `solicitacao_passe.tipo` é
`RENOVACAO` e `cartao_id` vem preenchido. O resto do fluxo é o mesmo.

## Linhas (2 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `linhas` | Busca, linhas salvas com o ponto mais próximo, todas as linhas | `linha`, `linha_salva`, `sentido`, `sentido_ponto`, `ponto`, `horario` | `linha_salva` |
| `linha-detalhe` | Sentido, mapa e a sequência de paradas com horário | `linha`, `sentido`, `sentido_ponto`, `ponto`, `horario` | |

Os horários por parada (6:22, 6:25, 6:27) vêm da view `vw_proximas_partidas`: partida do
`horario` mais `sentido_ponto.minutos_do_inicio`.

## Pontos e locais (7 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `pontos` | Busca, pontos salvos e pontos próximos até 1 km, com as linhas de cada um | `ponto`, `ponto_salvo`, `sentido_ponto`, `linha` | |
| `ponto-detalhe` | Distância, linhas que param ali e próximas chegadas | `ponto`, `sentido_ponto`, `sentido`, `linha`, `horario` | `ponto_salvo` |
| `locais-salvos` | Casa, Trabalho e favoritos | `local_salvo` | |
| `adicionar-local` | Endereço e apelido opcional | | `local_salvo` |
| `editar-informaçoes` | Dados do aluno e do responsável | `usuario`, `responsavel` | `usuario`, `responsavel` |
| `editar-informaçoes-2` | Mudar senha, com confirmação por email | `usuario` | `verificacao` |
| `confirmaçao email` | Aviso de que o link foi enviado | `verificacao` | |
| `reenvio email` | Pede novo envio do link | `verificacao` | `verificacao` |

## Busca de rota (7 telas)

| Tela | O que mostra | Lê | Grava |
|---|---|---|---|
| `buscar-rota01` | Campo de origem e destino, com locais salvos e sugestões | `local_salvo`, `ponto` | |
| `buscar-rote02` | Variação com o destino preenchido | `local_salvo`, `ponto` | |
| `buscar-rota03` | Lista de rotas possíveis, com duração e trocas | `linha`, `sentido`, `sentido_ponto`, `horario`, `ponto` | |
| `rota-detalhes` | Passo a passo do trajeto escolhido | as mesmas, mais `local_salvo` | |
| `rota-detalhes-2` | Variação com trecho expandido | idem | |
| `rota-indo` | Trajeto em andamento, com paradas listadas e "Parar trajeto" | idem | `trajeto`, `perna_trajeto` |
| `rota-indo-2` | Variação do trajeto em andamento | idem | `trajeto` |

O cálculo da rota acontece no servidor, lendo a rede de transporte. O que persiste é o
resultado da viagem que o usuário iniciou: um `trajeto` e suas `perna_trajeto`.

## Tabelas por frequência de uso

| Tabela | Telas que tocam nela |
|---|---|
| `ponto` | 14 |
| `linha` | 13 |
| `usuario` | 12 |
| `sentido_ponto` | 9 |
| `cartao` | 8 |
| `solicitacao_passe` | 8 |
| `sentido`, `horario` | 7 |
| `local_salvo` | 6 |
| `verificacao` | 6 |
| `responsavel` | 5 |
| `tarifa` | 4 |
| `documento_passe`, `movimento_cartao` | 3 |
| `preferencia`, `linha_salva`, `ponto_salvo`, `instituicao`, `solicitacao_linha` | 2 |
| `trajeto`, `perna_trajeto`, `tipo_cartao` | 2 |

`ponto` e `linha` são as tabelas mais lidas do app e quase nunca escritas, o que reforça a
decisão de deixá-las como dado de seed, com cache no backend.

## O que nenhuma tela pede

Ficou registrado para evitar que alguém invente tabela sem necessidade:

- Não existe tela de administração, de aprovação de passe ou de cadastro de linha.
- Não existe tela de troca de mensagens, avaliação ou comentário.
- "Perguntas frequentes" e "Relatar um problema" (em `perfil`) não têm tela de conteúdo no
  protótipo, então não viraram tabela.

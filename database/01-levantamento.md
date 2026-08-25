# 1. Levantamento de dados

Levanta que dados o aplicativo manipula, a partir das 55 telas do protótipo
no Figma e da apresentação do projeto. Alvo: PostgreSQL, backend Java Spring Boot.

## Entidades candidatas

| # | Entidade | De onde saiu | Atributos vistos na tela |
|---|---|---|---|
| 1 | usuario | fazer-cadastro-4, perfil | nome completo, cpf, rg, data_nascimento, email, senha, celular (ddd+numero), cep, endereço, foto |
| 2 | verificacao_celular | confirmar-codigo, codigo-cel-erro | código de 4 dígitos, validade, tentativas, status |
| 3 | verificacao_email | confirmacao-email, reenvio-email | token, validade, status |
| 4 | preferencia_usuario | perfil | notificações, modo escuro, estilo de avatar no mapa, diminuir animações, ordem da home |
| 5 | cartao | home, aba-cartao | numero (6 dígitos), tipo (Integral, Estudante), titular, cidade (LONDRINA), saldo em créditos |
| 6 | tipo_cartao | cartao-recarga | nome, preço por crédito (R$ 6,75 integral na tela de recarga, R$ 6,50 no histórico) |
| 7 | recarga | cartao-recarga, historico, popup-pagamento | cartao, quantidade de créditos, valor total, data, status, id externo do pagamento |
| 8 | uso_cartao | cartao-usando, popup-nfc | cartao, data/hora, linha, valor debitado |
| 9 | solicitacao_passe | solicitar-passe-01 a 06, renovar-passe-01 a 06 | tipo (solicitação ou renovação), etapa (4 passos), tipo de isenção (Integral 100%, Parcial 50%), data, formulário PDF gerado |
| 10 | responsavel | solicitar-passe-02, popup-pais-responsaveis | nome, cpf, rg, data_nascimento, telefone, endereço |
| 11 | instituicao_ensino | solicitar-passe-03 | nome |
| 12 | solicitacao_linha | solicitar-passe-03 | linhas necessárias, até 4 por solicitação |
| 13 | linha | linhas, linha-detalhe, home | codigo (123), nome (Jardim Santa Marta), cor |
| 14 | sentido_linha | linha-detalhe | linha, descrição (Terminal Central/Via Av. Brasil) |
| 15 | ponto (parada) | pontos, ponto-detalhe | nome/endereço, latitude, longitude |
| 16 | sentido_ponto | linha-detalhe | ordem da parada no sentido, horário previsto |
| 17 | horario | linha-detalhe, rota-detalhes | sentido, horário de partida, dia da semana (útil, sábado, domingo) |
| 18 | local_salvo | locais-salvos, home | usuario, rótulo (Casa, Trabalho, favorito), nome, endereço, lat/lon, ícone, ordem |
| 19 | linha_salva | home, linhas | usuario, linha |
| 20 | ponto_salvo | home, ponto-detalhe | usuario, ponto |
| 21 | busca_recente | buscar-rota01 | usuario, texto, local resolvido, data |
| 22 | trajeto | rota-detalhes, rota-indo | origem, destino, data, filtros (sair agora, menos trocas), pernas (caminhada, ônibus, baldeação) |

## Regras de negócio vistas na tela

- Um usuário tem mais de um cartão. A home mostra "1 de 2" e "+6 em outros cartões", então saldo é por cartão e existe um total somado.
- Saldo é contado em **créditos**, não em reais. O preço em reais entra só na recarga.
- O preço do crédito muda por tipo de cartão e muda no tempo, então precisa de vigência (as telas mostram R$ 6,75 e R$ 6,50 para o mesmo tipo).
- Pagamento acontece **fora do app** ("Você será redirecionado para fora do aplicativo"), então a recarga nasce pendente e é confirmada depois.
- Passe estudantil é um fluxo de 4 etapas e termina em um formulário PDF, com dados de aluno, responsável e instituição.
- Responsável só aparece quando o aluno é menor de idade (popup-pais-responsaveis).
- A solicitação de passe declara até 4 linhas de ônibus.
- Linha tem dois sentidos, e a lista de paradas com horário previsto é por sentido.
- Um ponto é atendido por várias linhas (ponto-detalhe mostra 8 códigos).
- Local salvo tem rótulos especiais (Casa e Trabalho aparecem fixos na home) além dos favoritos comuns.

## Decisões tomadas

1. **Escopo, 25/08/2026**: simulação visual do app. Sem integração com agência de transporte,
   validador de ônibus ou gateway de pagamento. Toda confirmação é local e imediata.
2. **Rede de transporte**: o banco é dono, e o cadastro entra por seed SQL versionado. Sem
   campos de importação externa e sem usuário administrador.
3. **Passe estudantil**: a solicitação guarda um `status` que a demo avança, sem entidade de
   análise e sem avaliador.
4. **Cartão**: recarga e uso viram uma tabela única de movimento. Recarga nasce confirmada.
5. **Históricos persistidos**: movimento do cartão e trajeto do usuário. Busca recente fica de fora.
6. **Saldo em dinheiro**: o cartão guarda reais, não créditos. "N créditos" nas telas é
   `piso(saldo_reais / tarifa vigente)`. A recarga aceita **valor livre** (R$ 50,00 num cartão de
   tarifa R$ 6,25), e o +/- de créditos da tela `cartao-recarga` é atalho de interface.
7. **Documentos do passe**: a etapa "Enviar documentos" exige 8 tipos de arquivo, então virou
   entidade própria (`documento_passe`), descoberta ao ler `renovar-passe-01`.
8. **Verificação**: código de 6 dígitos, usado no cadastro e na troca de senha, por SMS ou email.
9. **Modo visitante**: `login` tem "Usar sem login", e `aba-cartao-sem-login` mostra o cartão
   bloqueado. Não cria tabela, mas o backend precisa aceitar chamadas sem sessão nas telas de
   linha, ponto e rota.

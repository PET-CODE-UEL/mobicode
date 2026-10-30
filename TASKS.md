# TASKS

O que falta no MOBIcode, por área. O app é um protótipo que simula a ideia.

Legenda: `[ ]` falta. "Simulado" quer dizer que hoje a tela usa dado fixo do app
(`frontend/lib/dados/`) e o que falta é o endpoint e o dado correspondentes.

## Backend

O que existe: cadastro (`POST /api/usuario/cadastro`), login (`POST /api/usuario/login`),
cadastro de responsável (`POST /api/responsavel/cadastro-responsavel`), criar e conferir
verificação (`/api/verificacao/criar-verificacao` e `/verificar`).

### Para o que já existe funcionar de ponta a ponta

- [ ] Conexão com o banco no `application.properties` (hoje só tem o nome da aplicação)
- [ ] Configuração do Spring Security (está nas dependências, sem nenhuma configuração) e CORS para o app
- [ ] Preencher `criadoEm` e `atualizadoEm` ao cadastrar (a coluna é `NOT NULL` e a entidade deixa nula)
- [ ] Checagem de e-mail, CPF e celular repetidos: o controller compara um `Optional` com `null`
- [ ] `GET /me` ou equivalente: o app hoje guarda só o usuário devolvido no login

### Simulado no app, sem endpoint

- [ ] Perfil completo e editar informações (CPF, RG, nascimento, endereço)
- [ ] Mudar senha
- [ ] Envio do código de verificação (no app o código é simulado)
- [ ] Preferências (tabela `preferencia`)
- [ ] Linhas, sentidos, paradas e horários
- [ ] Pontos
- [ ] Busca de rota e trajeto (tabelas `trajeto` e `perna_trajeto`)
- [ ] Linhas salvas, pontos salvos e locais salvos
- [ ] Cartões, recarga, uso e histórico (`cartao`, `movimento_cartao`, `tipo_cartao`, `tarifa`)
- [ ] Passe estudantil: solicitar, renovar e documentos (`solicitacao_passe`, `documento_passe`, `solicitacao_linha`, `instituicao`)

## Database

O script `database/script_banco.sql` tem 22 tabelas. O Hibernate roda com `ddl-auto=none`,
então o script é a fonte do schema.

- [ ] Entidades e repositórios das tabelas que ainda não têm: só existem `Usuario`, `Responsavel` e `Verificacao`, faltam as outras 19
- [ ] Dados iniciais para as telas não ficarem vazias: linhas, pontos, horários, tipos de cartão, tarifas e instituições

## Frontend

As 55 telas do Figma existem e navegam. Login e cadastro falam com a API (`/api/usuario/...`);
o resto é simulado. `mise run dev:sim` roda sem back.

- [ ] Link "Não sabe seu CEP? Toque aqui para pesquisar" do cadastro (precisa do pacote `url_launcher`)
- [ ] Olhar o modo escuro tela por tela no app rodando (o cartão de transporte e o mapa têm cores fixas)
- [ ] Gravar no aparelho as preferências (modo escuro, reduzir animações, avatar, ordem da página inicial): hoje voltam ao padrão ao sair da conta

Trocar o simulado pela API, conforme o backend entregar (a tela passa a ler da API no lugar
de `conta` ou `rede`, em `frontend/lib/dados/`):

- [ ] Perfil completo e editar informações
- [ ] Mudar senha
- [ ] Responsável do menor no cadastro
- [ ] Linhas, detalhe da linha e horários
- [ ] Pontos e detalhe do ponto
- [ ] Busca de rota e andamento do trajeto
- [ ] Linhas, pontos e locais salvos
- [ ] Cartões, recarga, uso e histórico
- [ ] Passe estudantil
- [ ] Preferências

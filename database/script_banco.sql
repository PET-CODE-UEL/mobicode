-- 1. Criação do Schema
CREATE SCHEMA IF NOT EXISTS mobicode;

-- Configura o script para rodar dentro do schema recém-criado
SET search_path TO mobicode;

-- ==============================================================================
-- MÓDULO: Conta e Perfil
-- ==============================================================================

CREATE TABLE usuario (
    id BIGSERIAL PRIMARY KEY,
    nome_completo VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20),
    data_nascimento DATE NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    senha_hash VARCHAR(72) NOT NULL,
    celular CHAR(11) NOT NULL UNIQUE,
    cep CHAR(8) NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    foto_url VARCHAR(300),
    email_verificado BOOLEAN NOT NULL DEFAULT false,
    celular_verificado BOOLEAN NOT NULL DEFAULT false,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    responsavel_id BIGINT REFERENCES responsavel(id) ON DELETE SET NULL
);

CREATE TABLE preferencia (
    usuario_id BIGINT PRIMARY KEY REFERENCES usuario(id) ON DELETE CASCADE,
    notificacoes BOOLEAN NOT NULL DEFAULT true,
    modo_escuro BOOLEAN NOT NULL DEFAULT false,
    avatar_mapa VARCHAR(10) NOT NULL DEFAULT 'SETA' CHECK (avatar_mapa IN ('SETA', 'MASCOTE')),
    reduzir_animacoes BOOLEAN NOT NULL DEFAULT false,
    ordem_home JSONB NOT NULL
);

CREATE TABLE verificacao (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
    canal VARCHAR(10) NOT NULL CHECK (canal IN ('SMS', 'EMAIL')),
    finalidade VARCHAR(12) NOT NULL DEFAULT 'CADASTRO' CHECK (finalidade IN ('CADASTRO', 'TROCA_SENHA')),
    codigo VARCHAR(64) NOT NULL,
    expira_em TIMESTAMPTZ NOT NULL,
    usado_em TIMESTAMPTZ,
    tentativas SMALLINT NOT NULL DEFAULT 0,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Índice sugerido pelo doc para agilizar verificações pendentes
CREATE INDEX idx_verificacao_pendente ON verificacao(usuario_id, canal, finalidade) WHERE usado_em IS NULL;


-- ==============================================================================
-- MÓDULO: Rede de Transporte (Cadastros Base)
-- ==============================================================================

CREATE TABLE linha (
    id BIGSERIAL PRIMARY KEY,
    codigo VARCHAR(6) NOT NULL UNIQUE,
    nome VARCHAR(80) NOT NULL,
    cor_hex CHAR(7)
);

CREATE TABLE sentido (
    id BIGSERIAL PRIMARY KEY,
    linha_id BIGINT NOT NULL REFERENCES linha(id) ON DELETE CASCADE,
    descricao VARCHAR(120) NOT NULL,
    orientacao VARCHAR(6) NOT NULL CHECK (orientacao IN ('IDA', 'VOLTA')),
    UNIQUE (linha_id, descricao)
);

CREATE TABLE ponto (
    id BIGSERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    endereco VARCHAR(200),
    latitude NUMERIC(9,6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC(9,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    cidade VARCHAR(60) NOT NULL DEFAULT 'Londrina',
    uf CHAR(2) NOT NULL DEFAULT 'PR'
);

CREATE TABLE sentido_ponto (
    sentido_id BIGINT NOT NULL REFERENCES sentido(id) ON DELETE CASCADE,
    ordem SMALLINT NOT NULL,
    ponto_id BIGINT NOT NULL REFERENCES ponto(id),
    minutos_do_inicio SMALLINT NOT NULL CHECK (minutos_do_inicio >= 0),
    PRIMARY KEY (sentido_id, ordem)
);

CREATE TABLE horario (
    id BIGSERIAL PRIMARY KEY,
    sentido_id BIGINT NOT NULL REFERENCES sentido(id) ON DELETE CASCADE,
    partida TIME NOT NULL,
    tipo_dia VARCHAR(8) NOT NULL CHECK (tipo_dia IN ('UTIL', 'SABADO', 'DOMINGO')),
    UNIQUE (sentido_id, tipo_dia, partida)
);


-- ==============================================================================
-- MÓDULO: Cartão e Pagamento
-- ==============================================================================

CREATE TABLE tipo_cartao (
    id BIGSERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE CHECK (codigo IN ('INTEGRAL', 'ESTUDANTE')),
    nome VARCHAR(40) NOT NULL
);

CREATE TABLE tarifa (
    id BIGSERIAL PRIMARY KEY,
    tipo_cartao_id BIGINT NOT NULL REFERENCES tipo_cartao(id),
    valor NUMERIC(8,2) NOT NULL CHECK (valor > 0),
    vigente_de DATE NOT NULL,
    vigente_ate DATE
);

CREATE TABLE cartao (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuario(id),
    tipo_cartao_id BIGINT NOT NULL REFERENCES tipo_cartao(id),
    numero CHAR(6) NOT NULL UNIQUE,
    cidade VARCHAR(60) NOT NULL DEFAULT 'Londrina',
    saldo_reais NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (saldo_reais >= 0),
    isencao VARCHAR(10) CHECK (isencao IN ('INTEGRAL', 'PARCIAL')),
    principal BOOLEAN NOT NULL DEFAULT false,
    ativo BOOLEAN NOT NULL DEFAULT true,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Regra: Um único cartão principal por usuário
CREATE UNIQUE INDEX idx_cartao_principal ON cartao(usuario_id) WHERE principal = true;

CREATE TABLE movimento_cartao (
    id BIGSERIAL PRIMARY KEY,
    cartao_id BIGINT NOT NULL REFERENCES cartao(id),
    tipo VARCHAR(10) NOT NULL CHECK (tipo IN ('RECARGA', 'USO')),
    valor NUMERIC(8,2) NOT NULL CHECK ((tipo = 'RECARGA' AND valor > 0) OR (tipo = 'USO' AND valor < 0)),
    tarifa_aplicada NUMERIC(8,2) NOT NULL,
    creditos_equivalentes SMALLINT GENERATED ALWAYS AS (floor(abs(valor) / tarifa_aplicada)) STORED,
    linha_id BIGINT REFERENCES linha(id),
    ocorrido_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Índice para ordenação do histórico
CREATE INDEX idx_movimento_extrato ON movimento_cartao(cartao_id, ocorrido_em DESC);


-- ==============================================================================
-- MÓDULO: Passe Estudantil
-- ==============================================================================

CREATE TABLE instituicao (
    id BIGSERIAL PRIMARY KEY,
    nome VARCHAR(160) NOT NULL UNIQUE
);

CREATE TABLE responsavel (
    id BIGSERIAL PRIMARY KEY,
    nome_completo VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20),
    data_nascimento DATE NOT NULL,
    telefone CHAR(11) NOT NULL UNIQUE,
    cep CHAR(8) NOT NULL,
    endereco VARCHAR(200) NOT NULL
);

CREATE TABLE solicitacao_passe (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuario(id),
    instituicao_id BIGINT NOT NULL REFERENCES instituicao(id),
    responsavel_id BIGINT REFERENCES responsavel(id),
    cartao_id BIGINT REFERENCES cartao(id),
    tipo VARCHAR(15) NOT NULL CHECK (tipo IN ('SOLICITACAO', 'RENOVACAO')),
    isencao VARCHAR(10) NOT NULL CHECK (isencao IN ('INTEGRAL', 'PARCIAL')),
    status VARCHAR(12) NOT NULL DEFAULT 'RASCUNHO' CHECK (status IN ('RASCUNHO', 'ENVIADA', 'EM_ANALISE', 'APROVADA', 'NEGADA')),
    etapa SMALLINT NOT NULL DEFAULT 1 CHECK (etapa BETWEEN 1 AND 4),
    formulario_url VARCHAR(300),
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE documento_passe (
    id BIGSERIAL PRIMARY KEY,
    solicitacao_id BIGINT NOT NULL REFERENCES solicitacao_passe(id) ON DELETE CASCADE,
    tipo VARCHAR(24) NOT NULL CHECK (tipo IN ('FORMULARIO', 'ID_ALUNO', 'CPF_ALUNO', 'ID_RESPONSAVEL', 'CPF_RESPONSAVEL', 'COMPROVANTE_ENDERECO', 'DECLARACAO_MATRICULA', 'GRADE_CURRICULAR')),
    arquivo_url VARCHAR(300) NOT NULL,
    enviado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (solicitacao_id, tipo)
);

CREATE TABLE solicitacao_linha (
    solicitacao_id BIGINT NOT NULL REFERENCES solicitacao_passe(id) ON DELETE CASCADE,
    linha_id BIGINT NOT NULL REFERENCES linha(id),
    PRIMARY KEY (solicitacao_id, linha_id)
);


-- ==============================================================================
-- MÓDULO: Favoritos e Navegação
-- ==============================================================================

CREATE TABLE local_salvo (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
    rotulo VARCHAR(10) NOT NULL CHECK (rotulo IN ('CASA', 'TRABALHO', 'FAVORITO')),
    nome VARCHAR(120) NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    ponto_id BIGINT REFERENCES ponto(id),
    ordem SMALLINT NOT NULL DEFAULT 0
);
-- Regra: No máximo uma CASA e um TRABALHO por usuário
CREATE UNIQUE INDEX idx_local_casa ON local_salvo(usuario_id) WHERE rotulo = 'CASA';
CREATE UNIQUE INDEX idx_local_trabalho ON local_salvo(usuario_id) WHERE rotulo = 'TRABALHO';

CREATE TABLE linha_salva (
    usuario_id BIGINT NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
    linha_id BIGINT NOT NULL REFERENCES linha(id) ON DELETE CASCADE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (usuario_id, linha_id)
);

CREATE TABLE ponto_salvo (
    usuario_id BIGINT NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
    ponto_id BIGINT NOT NULL REFERENCES ponto(id) ON DELETE CASCADE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (usuario_id, ponto_id)
);

CREATE TABLE trajeto (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
    origem_nome VARCHAR(120) NOT NULL,
    origem_lat NUMERIC(9,6),
    origem_lon NUMERIC(9,6),
    destino_nome VARCHAR(120) NOT NULL,
    destino_lat NUMERIC(9,6),
    destino_lon NUMERIC(9,6),
    duracao_min SMALLINT,
    iniciado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    concluido_em TIMESTAMPTZ
);

CREATE TABLE perna_trajeto (
    trajeto_id BIGINT NOT NULL REFERENCES trajeto(id) ON DELETE CASCADE,
    ordem SMALLINT NOT NULL,
    modo VARCHAR(12) NOT NULL CHECK (modo IN ('CAMINHADA', 'ONIBUS', 'BALDEACAO')),
    sentido_id BIGINT REFERENCES sentido(id),
    ponto_embarque_id BIGINT REFERENCES ponto(id),
    ponto_desembarque_id BIGINT REFERENCES ponto(id),
    distancia_m INTEGER,
    duracao_min SMALLINT NOT NULL,
    paradas SMALLINT,
    PRIMARY KEY (trajeto_id, ordem)
);
package br.uel.backend_mobicode.entities;

import jakarta.persistence.*;

import java.time.OffsetDateTime;
import java.time.LocalDate;

@Entity
@Table(name = "verificacao")
public class Verificacao {
    
    @Id
    @GeneratedValue (strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "usuario_id", nullable = false)
    private Usuario usuario;

    @Column (nullable = false, length = 10)
    private String canal;

    @Column (nullable = false, length = 12)
    private String finalidade;

    @Column (nullable = false, length = 64)
    private String codigo;

    @Column (nullable = false)
    private OffsetDateTime expiraEm;

    @Column
    private OffsetDateTime usadoEm;

    @Column (nullable = false)
    private Short tentativas = 0;

    @Column (nullable = false)
    private OffsetDateTime criadoEm = OffsetDateTime.now();

}

/*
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
*/
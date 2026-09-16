package br.uel.backend_mobicode.entities;

import jakarta.persistence.*;

import java.time.OffsetDateTime;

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
    private short tentativas = 0;

    @Column (nullable = false)
    private OffsetDateTime criadoEm = OffsetDateTime.now();

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public void setUsuario(Usuario usuario) {
        this.usuario = usuario;
    }

    public String getCanal() {
        return canal;
    }

    public void setCanal(String canal) {
        this.canal = canal;
    }

    public String getFinalidade() {
        return finalidade;
    }

    public void setFinalidade(String finalidade) {
        this.finalidade = finalidade;
    }

    public String getCodigo() {
        return codigo;
    }
    
    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public OffsetDateTime getExpiraEm() {
        return expiraEm;
    }

    public void setExpiraEm(OffsetDateTime expiraEm) {
        this.expiraEm = expiraEm;
    }

    public OffsetDateTime getUsadoEm() {
        return usadoEm;
    }

    public void setUsadoEm(OffsetDateTime usadoEm) {
        this.usadoEm = usadoEm;
    }

    public short getTentativas() {
        return tentativas;
    }

    public void setTentativas(short tentativas) {
        this.tentativas = tentativas;
    }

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
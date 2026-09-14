package br.uel.backend_mobicode.entities;

import jakarta.persistence.*;

import java.time.OffsetDateTime;
import java.time.LocalDate;

@Entity
@Table(name = "usuario")
public class Usuario {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column (nullable = false)
    private String nomeCompleto;

    @Column (nullable = false, unique = true, length = 11)
    private String cpf;

    @Column (length = 20)
    private String rg;

    @Column (nullable = false)
    private LocalDate dataNascimento;

    @Column (nullable = false, unique = true, length = 160)
    private String email;

    @Column (nullable = false, length = 72)
    private String senhaHash;

    @Column (nullable = false, length = 11, unique = true)
    private String celular;

    @Column (nullable = false, length = 8)
    private String cep;

    @Column (nullable = false, length = 200)
    private String endereco;

    @Column (length = 300)
    private String fotoUrl;
    
    @Column (nullable = false)
    private Boolean emailVerificado = false;

    @Column (nullable = false)
    private Boolean celularVerificado = false;

    @Column (nullable = false)
    private OffsetDateTime criadoEm;

    @Column (nullable = false)
    private OffsetDateTime atualizadoEm;

}


/*
CREATE TABLE usuario (
    id BIGSERIAL PRIMARY KEY,
    nome_completo VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20),
    data_nascimento DATE NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    senha_hash VARCHAR(72) NOT NULL,
    celular CHAR(11) NOT NULL,
    cep CHAR(8) NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    foto_url VARCHAR(300),
    email_verificado BOOLEAN NOT NULL DEFAULT false,
    celular_verificado BOOLEAN NOT NULL DEFAULT false,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
*/
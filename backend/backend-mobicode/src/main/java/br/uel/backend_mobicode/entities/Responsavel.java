package br.uel.backend_mobicode.entities;

import jakarta.persistence.*;

import java.time.LocalDate;

@Entity
@Table(name = "responsavel")
public class Responsavel {
    
    @Id
    @GeneratedValue (strategy = GenerationType.IDENTITY)
    private Long id;

    @Column (nullable = false)
    private String nomeCompleto;

    @Column (nullable = false, unique = true, length = 11)
    private String cpf;

    @Column (length = 20)
    private String rg;

    @Column (nullable = false)
    private LocalDate dataNascimento;

    @Column (nullable = false, length = 11, unique = true)
    private String telefone;

    @Column (nullable = false, length = 8)
    private String cep;

    @Column (nullable = false, length = 200)
    private String endereco;

    public Long getId() {
        return id;
    }

    public String getNomeCompleto() {
        return nomeCompleto;
    }

    public void setNomeCompleto(String nomeCompleto) {
        this.nomeCompleto = nomeCompleto;
    }

    public String getCpf() {
        return cpf;
    }

    public void setCpf(String cpf) {
        this.cpf = cpf;
    }

    public String getRg() {
        return rg;
    }

    public void setRg(String rg) {
        this.rg = rg;
    }

    public String getTelefone() {
        return telefone;
    }

    public void setTelefone(String telefone) {
        this.telefone = telefone;
    }
    
}

/*
CREATE TABLE responsavel (
    id BIGSERIAL PRIMARY KEY,
    nome_completo VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    rg VARCHAR(20),
    data_nascimento DATE NOT NULL,
    telefone CHAR(11) NOT NULL,
    cep CHAR(8) NOT NULL,
    endereco VARCHAR(200) NOT NULL
);
*/

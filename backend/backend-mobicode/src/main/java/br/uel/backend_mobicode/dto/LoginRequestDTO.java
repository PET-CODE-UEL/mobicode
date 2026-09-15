package br.uel.backend_mobicode.dto;

/*
    * DTO para requisição de login.

    @param dadoLogin: Pode ser o CPF, e-mail ou celular do usuário.
    @param senha: Senha do usuário.
*/
public record LoginRequestDTO(String dadoLogin, String senha) {}
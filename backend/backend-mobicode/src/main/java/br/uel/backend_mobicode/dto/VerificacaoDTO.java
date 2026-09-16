package br.uel.backend_mobicode.dto;

/*
    * DTO para requisição de login.

    @param usuarioId: ID do usuário.
    @param canal: Canal de verificação (SMS ou Email).
    @param finalidade: Finalidade da verificação (ex: 'CADASTRO', 'TROCA_SENHA').
*/
public record VerificacaoDTO(Long usuarioId, String canal, String finalidade) {}
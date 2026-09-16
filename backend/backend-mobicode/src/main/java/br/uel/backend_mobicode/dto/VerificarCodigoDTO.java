package br.uel.backend_mobicode.dto;

/*
    * DTO para requisição de verificação de código.

    @param validacaoId: ID da verificação.
    @param codigo: Código a ser verificado.
*/
public record VerificarCodigoDTO(Long verificacaoId, String codigo) {}
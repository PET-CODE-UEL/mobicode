package br.uel.backend_mobicode.dto;

import br.uel.backend_mobicode.entities.Usuario;

import java.time.OffsetDateTime;
import java.time.LocalDate;

/*
    * DTO para resposta de usuário ao frontend.

    parametros: todos os atributos da entidade Usuario, exceto a senha.
*/
public record UsuarioResponseDTO(
    Long id,
    String nomeCompleto,
    String cpf,
    String rg,
    LocalDate dataNascimento,
    String email,
    String celular,
    String cep,
    String endereco,
    String fotoUrl,
    Boolean emailVerificado,
    Boolean celularVerificado,
    OffsetDateTime criadoEm,
    OffsetDateTime atualizadoEm
) {
    // Método para converter a Entity no DTO
    public static UsuarioResponseDTO fromEntity(Usuario u) {
        return new UsuarioResponseDTO(
            u.getId(),
            u.getNomeCompleto(),
            u.getCpf(),
            u.getRg(),
            u.getDataNascimento(),
            u.getEmail(),
            u.getCelular(),
            u.getCep(),
            u.getEndereco(),
            u.getFotoUrl(),
            u.getEmailVerificado(),
            u.getCelularVerificado(),
            u.getCriadoEm(),
            u.getAtualizadoEm()
        );
    }
}
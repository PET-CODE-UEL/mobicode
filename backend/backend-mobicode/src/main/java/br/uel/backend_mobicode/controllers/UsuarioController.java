package br.uel.backend_mobicode.controllers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.http.HttpStatus;
import java.util.Map;
import java.util.Optional;

import br.uel.backend_mobicode.entities.Usuario;
import br.uel.backend_mobicode.entities.Responsavel;
import br.uel.backend_mobicode.entities.Verificacao;

import br.uel.backend_mobicode.repositories.UsuarioRepository;
import br.uel.backend_mobicode.repositories.ResponsavelRepository;
import br.uel.backend_mobicode.repositories.VerificacaoRepository;

import br.uel.backend_mobicode.dto.LoginRequestDTO;
import br.uel.backend_mobicode.dto.UsuarioResponseDTO;

@RestController
@RequestMapping("/api/usuario")
@CrossOrigin(origins = "*")
public class UsuarioController {
    
    @Autowired 
    private UsuarioRepository usuarioRepository;
    
    @Autowired 
    private ResponsavelRepository responsavelRepository;

    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(); // Método Hash para a senha

    /*
    * Método para cadastrar um novo usuário no banco.
    * Recebe um DTO com os dados do usuário e retorna uma resposta com o resultado do cadastro.
    */
    @PostMapping ("/cadastro")
    public ResponseEntity<?> cadastrarUsuario(@RequestBody Usuario usuario) {

        try {
            // Verifica se o email, CPF ou celular já estão cadastrados
            if (usuarioRepository.findByEmail(usuario.getEmail()) != null) {
                return ResponseEntity.badRequest().body(Map.of("message", "Email já cadastrado."));
            } else if (usuarioRepository.findByCpf(usuario.getCpf()) != null) {
                return ResponseEntity.badRequest().body(Map.of("message", "CPF já cadastrado."));
            } else if (usuarioRepository.findByCelular(usuario.getCelular()) != null) {
                return ResponseEntity.badRequest().body(Map.of("message", "Celular já cadastrado."));
            }

            // Hash da senha antes de salvar
            String senhaHash = encoder.encode(usuario.getSenhaHash());
            usuario.setSenhaHash(senhaHash);

            Usuario novoUsuario = usuarioRepository.save(usuario);
            
            return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("message", "Conta criada com sucesso.", "id", novoUsuario.getId()));

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Erro interno ao criar conta."));
        }
    }

    /*
    * Método para o login de usuário.
    * Recebe um DTO com o dado de login (CPF, e-mail ou celular) e a senha.
    * Retorna um DTO de resposta com os dados do usuário, exceto a senha.
    */
    @PostMapping("/login")
    public ResponseEntity<?> loginUsuario(@RequestBody LoginRequestDTO loginRequest) {
        try {
            // Tenta encontrar pelo login (email, CPF ou celular)
            Optional<Usuario> usuarioOpt = usuarioRepository.findByLogin(loginRequest.dadoLogin());

            // Verifica se a senha fornecida corresponde ao hash armazenado
            if (usuarioOpt.isEmpty() || !encoder.matches(loginRequest.senha(), usuarioOpt.get().getSenhaHash())) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Usuário ou senha inválidos."));
            }

            // Login bem-sucedido, cria o DTO de resposta
            UsuarioResponseDTO usuarioResponse = UsuarioResponseDTO.fromEntity(usuarioOpt.get());

            // Retorna o objeto de resposta
            return ResponseEntity.ok(usuarioResponse);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Erro interno ao processar login."));
        }

    }

}

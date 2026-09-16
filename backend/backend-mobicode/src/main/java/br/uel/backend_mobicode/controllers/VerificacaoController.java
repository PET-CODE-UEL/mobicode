package br.uel.backend_mobicode.controllers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;

import java.time.OffsetDateTime;
import java.util.Map;
import java.util.Optional;

import br.uel.backend_mobicode.entities.Usuario;
import br.uel.backend_mobicode.entities.Verificacao;

import br.uel.backend_mobicode.repositories.UsuarioRepository;
import br.uel.backend_mobicode.repositories.VerificacaoRepository;

import br.uel.backend_mobicode.dto.VerificacaoDTO;
import br.uel.backend_mobicode.dto.VerificarCodigoDTO;

@RestController
@RequestMapping("/api/verificacao")
@CrossOrigin(origins = "*")
public class VerificacaoController {
    
    @Autowired 
    private VerificacaoRepository verificacaoRepository;

    @Autowired 
    private UsuarioRepository usuarioRepository;

    /*
    * Método para criar um novo verificador.
    * Recebe um DTO com o ID do usuário, o canal de verificação e a finalidade.
    * Retorna uma resposta com o ID da verificação criada, caso tenha sucesso.
    */
    @PostMapping ("/criar-verificacao")
    public ResponseEntity<?> criarVerificacao(@RequestBody VerificacaoDTO verificacao) {

        try {
            if (verificacao.usuarioId() == null || verificacao.canal() == null || verificacao.finalidade() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Dados incompletos para criar a verificação."));
            }

            Optional<Usuario> usuarioOpt = usuarioRepository.findById(verificacao.usuarioId());
            if (usuarioOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Usuário não encontrado."));
            }

            String codigo = String.format("%06d", (int)(Math.random() * 1000000)); // Gera um código de 6 dígitos

            Verificacao novaVerificacao = new Verificacao();
            novaVerificacao.setUsuario(usuarioOpt.get());
            novaVerificacao.setCanal(verificacao.canal());
            novaVerificacao.setFinalidade(verificacao.finalidade());
            novaVerificacao.setCodigo(codigo);
            novaVerificacao.setExpiraEm(java.time.OffsetDateTime.now().plusMinutes(15)); // Código expira em 15 minutos

            Verificacao verificacaoSalva = verificacaoRepository.save(novaVerificacao);

            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(Map.of("message", "Verificação criada com sucesso.", "id", verificacaoSalva.getId(), 
                                    "codigo", verificacaoSalva.getCodigo(), "expiracao", verificacaoSalva.getExpiraEm()));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Erro interno ao criar verificação."));
        }
    }

    /*
    * Método para verificar um código.
    * Recebe o ID da verificação e o código a ser verificado.
    * Retorna uma resposta indicando se o código é válido ou não. 
    * Caso não seja válido, retorna também o número de tentativas.
    * Caso seja válido, atualiza a flag de verificação do usuário e retorna a data de expiração do código (para ser validado no frontend).
    */
    @PostMapping("/verificar")
    public ResponseEntity<?> verificar(@RequestBody VerificarCodigoDTO verificador) {
        try {
            if (verificador.verificacaoId() == null || verificador.codigo() == null) {
                return ResponseEntity.badRequest().body(Map.of("message", "Dados incompletos para a verificação."));
            }

            Optional<Verificacao> optVerificacao = verificacaoRepository.findById(verificador.verificacaoId());
            if (optVerificacao.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Verificação não encontrada."));
            }

            Verificacao verificacao = optVerificacao.get();

            // Valida se o código já foi utilizado
            if (verificacao.getUsadoEm() != null) {
                return ResponseEntity.badRequest().body(Map.of("message", "Este código de verificação já foi utilizado."));
            }

            // Valida se o código expirou
            if (OffsetDateTime.now().isAfter(verificacao.getExpiraEm())) {
                return ResponseEntity.badRequest().body(Map.of("message", "O código de verificação expirou. Solicite um novo."));
            }

            // Valida se excedeu o limite máximo de tentativas (5 tentativas)
            if (verificacao.getTentativas() >= 5) {
                return ResponseEntity.badRequest().body(Map.of("message", "Limite de tentativas excedido. Solicite um novo código."));
            }

            // Valida o código
            if (verificador.codigo().equals(verificacao.getCodigo())) {
                verificacao.setUsadoEm(OffsetDateTime.now());
                verificacaoRepository.save(verificacao);

                // Atualiza a flag de verificação do usuário
                Usuario usuario = verificacao.getUsuario(); 
                if ("EMAIL".equalsIgnoreCase(verificacao.getCanal())) {
                    usuario.setEmailVerificado(true);
                } else if ("SMS".equalsIgnoreCase(verificacao.getCanal())) {
                    usuario.setCelularVerificado(true);
                }
                usuarioRepository.save(usuario);

                return ResponseEntity.ok(Map.of("message", "Código validado com sucesso.", "expiracao", verificacao.getExpiraEm()));
            } else {
                verificacao.setTentativas((short) (verificacao.getTentativas() + 1));
                verificacaoRepository.save(verificacao);

                return ResponseEntity.badRequest()
                        .body(Map.of("message", "Código incorreto.", "tentativas", verificacao.getTentativas()));
            }

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Erro interno ao processar validação."));
        }
    }

}

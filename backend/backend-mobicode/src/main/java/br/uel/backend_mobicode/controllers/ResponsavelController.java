package br.uel.backend_mobicode.controllers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import java.util.Map;
import java.util.Optional;

import br.uel.backend_mobicode.entities.Responsavel;

import br.uel.backend_mobicode.repositories.ResponsavelRepository;


@RestController
@RequestMapping("/api/responsavel")
@CrossOrigin(origins = "*")
public class ResponsavelController {
    
    @Autowired 
    private ResponsavelRepository responsavelRepository;

    /*
    * Método para cadastrar um novo responsável no banco.
    * Recebe um objeto do responsável e retorna uma resposta com o resultado do cadastro.
    */
    @PostMapping ("/cadastro-responsavel")
    public ResponseEntity<?> cadastrarResponsavel(@RequestBody Responsavel responsavel) {

        try {

            // Busca por CPF e telefone para verificar se já existem registros
            Optional<Responsavel> buscaPorCpf = responsavelRepository.findByCpf(responsavel.getCpf());
            Optional<Responsavel> buscaPorTelefone = responsavelRepository.findByTelefone(responsavel.getTelefone());

            // Se o responsavel já existir, retorna uma resposta com o ID do registro existente
            if (buscaPorCpf.isPresent()) {
                return ResponseEntity.badRequest().body(Map.of("message", "CPF já cadastrado.", "id", buscaPorCpf.get().getId()));
            } else if (buscaPorTelefone.isPresent()) {
                return ResponseEntity.badRequest().body(Map.of("message", "Celular já cadastrado.", "id", buscaPorTelefone.get().getId()));
            }

            Responsavel novoResponsavel = responsavelRepository.save(responsavel);
            
            return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("message", "Registro do responsável criado com sucesso.", "id", novoResponsavel.getId()));

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Erro interno ao criar o registro do responsável."));
        }
    }

}

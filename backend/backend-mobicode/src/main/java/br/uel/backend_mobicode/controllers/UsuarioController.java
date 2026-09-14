package br.uel.backend_mobicode.controllers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import br.uel.backend_mobicode.entities.Usuario;
import br.uel.backend_mobicode.entities.Responsavel;
import br.uel.backend_mobicode.entities.Verificacao;

import br.uel.backend_mobicode.repositories.UsuarioRepository;
import br.uel.backend_mobicode.repositories.ResponsavelRepository;
import br.uel.backend_mobicode.repositories.VerificacaoRepository;

@RestController
@RequestMapping("/api/usuario")
@CrossOrigin(origins = "*")
public class UsuarioController {
    
    @Autowired 
    private UsuarioRepository usuarioRepository;
    
    @Autowired 
    private ResponsavelRepository responsavelRepository;

    @Autowired 
    private VerificacaoRepository verificacaoRepository;

}

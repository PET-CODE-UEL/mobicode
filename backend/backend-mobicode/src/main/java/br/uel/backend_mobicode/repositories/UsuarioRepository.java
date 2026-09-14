package br.uel.backend_mobicode.repositories;

import br.uel.backend_mobicode.entities.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository 
public interface UsuarioRepository extends JpaRepository<Usuario, Long> {
    
    Optional<Usuario> findByCpf(String cpf);
    
    Optional<Usuario> findByEmail(String email);

    Optional<Usuario> findByCelular(String celular);
    
}

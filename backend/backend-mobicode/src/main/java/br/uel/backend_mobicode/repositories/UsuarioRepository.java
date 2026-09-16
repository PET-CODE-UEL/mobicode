package br.uel.backend_mobicode.repositories;

import br.uel.backend_mobicode.entities.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

@Repository 
public interface UsuarioRepository extends JpaRepository<Usuario, Long> {
    
    Optional<Usuario> findByCpf(String cpf);
    
    Optional<Usuario> findByEmail(String email);

    Optional<Usuario> findByCelular(String celular);

    Optional<Usuario> findById(Long id);

    @Query ("SELECT u FROM Usuario u WHERE u.email = :login OR u.cpf = :login OR u.celular = :login")
    Optional<Usuario> findByLogin(@Param("login") String login);
    
}

package br.uel.backend_mobicode.repositories;

import br.uel.backend_mobicode.entities.Verificacao;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository 
public interface VerificacaoRepository extends JpaRepository<Verificacao, Long> {
}

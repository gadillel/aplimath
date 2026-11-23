package com.aplimath.repository;

import com.aplimath.model.Exercice;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ExerciceRepository extends JpaRepository<Exercice, Long> {

    Optional<Exercice> findByMenueAndNiveau1AndNiveau2AndNiveau3(
            String menue, String niveau1, String niveau2, String niveau3);

    List<Exercice> findByMenueAndNiveau1AndNiveau2(
            String menue, String niveau1, String niveau2);
}

package com.aplimath.repository;

import com.aplimath.model.Exercice;
import com.aplimath.model.Score;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ScoreRepository extends JpaRepository<Score, Long> {

    List<Score> findByLoginOrderByDateDesc(String login);

    Optional<Score> findFirstByLoginAndExerciceOrderByScoreDesc(String login, Exercice exercice);

    List<Score> findByLoginAndExerciceOrderByScoreDesc(String login, Exercice exercice);

    List<Score> findByExerciceOrderByScoreDesc(Exercice exercice);

    List<Score> findByExerciceOrderByScoreDescDateAsc(Exercice exercice);
}

package com.aplimath.config;

import com.aplimath.model.Exercice;
import com.aplimath.model.Topic;
import com.aplimath.model.User;
import com.aplimath.repository.ExerciceRepository;
import com.aplimath.repository.ScoreRepository;
import com.aplimath.repository.TopicRepository;
import com.aplimath.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Configuration
public class DataSeeder {

    @Bean
    CommandLineRunner seedTopics(TopicRepository topicRepository) {
        return args -> {
            if (topicRepository.count() == 0) {
                topicRepository.save(new Topic("Algèbre", "Équations, polynômes et structures algébriques"));
                topicRepository.save(new Topic("Analyse", "Limites, dérivées et intégrales"));
                topicRepository.save(new Topic("Géométrie", "Figures, angles et transformations"));
                topicRepository.save(new Topic("Heure", "Lire l'heure et les durées"));
                topicRepository.save(new Topic("Physique", "Grandeurs, unités et phénomènes"));
            }
        };
    }

    @Bean
    CommandLineRunner seedExercices(ExerciceRepository exerciceRepository, ScoreRepository scoreRepository) {
        return args -> {
            if (exerciceRepository.count() == 0) {
                seedOperation(exerciceRepository, "Algèbre", "addition", additionVariants());
                seedOperation(exerciceRepository, "Algèbre", "soustraction", soustractionVariants());
                seedOperation(exerciceRepository, "Algèbre", "multiplication", multiplicationVariants());
                seedOperation(exerciceRepository, "Algèbre", "division", divisionVariants());
                seedOperation(exerciceRepository, "Algèbre", "fraction", fractionVariants());
                seedOperation(exerciceRepository, "Physique", "mesure", mesureVariants());
                seedOperation(exerciceRepository, "Géométrie", "forme", formeVariants());
                seedOperation(exerciceRepository, "Heure", "lire", lireVariants());
            } else {
                for (int niveau = 1; niveau <= 3; niveau++) {
                    int n = niveau;
                    exerciceRepository
                            .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                    "Algèbre", "addition", "niveau " + n, "chrono 20s")
                            .ifPresent(old -> {
                                if (exerciceRepository
                                        .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                "Algèbre", "addition", "niveau " + n, "marathon")
                                        .isEmpty()) {
                                    old.setNiveau3("marathon TMP" + old.getId());
                                    exerciceRepository.save(old);
                                    old.setNiveau3("marathon");
                                    old.setDuree(20);
                                    exerciceRepository.save(old);
                                }
                            });
                    if (niveau == 3) {
                        String[][] renames = {
                                {"chrono 24s", "chrono 30s"},
                                {"chrono 23s", "chrono 20s"}
                        };
                        for (String[] rename : renames) {
                            String oldVariant = rename[0];
                            String newVariant = rename[1];
                            exerciceRepository
                                    .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                            "Algèbre", "addition", "niveau " + n, oldVariant)
                                    .ifPresent(old -> {
                                        if (exerciceRepository
                                                .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                        "Algèbre", "addition", "niveau " + n, newVariant)
                                                .isEmpty()) {
                                            old.setNiveau3("chrono TMP" + old.getId());
                                            exerciceRepository.save(old);
                                            old.setNiveau3(newVariant);
                                            old.setDuree(secondsOf(newVariant));
                                            exerciceRepository.save(old);
                                        }
                                    });
                        }
                    }
                    if (niveau == 1) {
                        String[][] renames = {
                                {"chrono 13s", "chrono 12s"},
                                {"chrono 11s", "chrono 10s"},
                                {"chrono 9s", "chrono 8s"}
                        };
                        for (String[] rename : renames) {
                            String oldVariant = rename[0];
                            String newVariant = rename[1];
                            exerciceRepository
                                    .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                            "Algèbre", "soustraction", "niveau " + n, oldVariant)
                                    .ifPresent(old -> {
                                        if (exerciceRepository
                                                .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                        "Algèbre", "soustraction", "niveau " + n, newVariant)
                                                .isEmpty()) {
                                            old.setNiveau3("chrono TMP" + old.getId());
                                            exerciceRepository.save(old);
                                            old.setNiveau3(newVariant);
                                            old.setDuree(secondsOf(newVariant));
                                            exerciceRepository.save(old);
                                        }
                                    });
                        }
                    }
                    if (niveau == 2) {
                        exerciceRepository
                                .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                        "Algèbre", "soustraction", "niveau " + n, "chrono 26s")
                                .ifPresent(old -> {
                                    if (exerciceRepository
                                            .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                    "Algèbre", "soustraction", "niveau " + n, "chrono 20s")
                                            .isEmpty()) {
                                        old.setNiveau3("chrono TMP" + old.getId());
                                        exerciceRepository.save(old);
                                        old.setNiveau3("chrono 20s");
                                        old.setDuree(20);
                                        exerciceRepository.save(old);
                                    }
                                });
                    }
                    String[][] multiplicationRenames = niveau == 1 ? new String[][]{{"chrono 20s", "chrono 6s"}}
                            : niveau == 2 ? new String[][]{
                                    {"chrono 20s", "chrono 60s"},
                                    {"chrono 15s", "chrono 50s"},
                                    {"chrono 10s", "chrono 40s"}
                            }
                            : new String[][]{{"chrono 60s", "chrono 2s"}};
                    for (String[] rename : multiplicationRenames) {
                        String oldVariant = rename[0];
                        String newVariant = rename[1];
                        exerciceRepository
                                .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                        "Algèbre", "multiplication", "niveau " + n, oldVariant)
                                .ifPresent(old -> {
                                    if (exerciceRepository
                                            .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                    "Algèbre", "multiplication", "niveau " + n, newVariant)
                                            .isEmpty()) {
                                        old.setNiveau3("chrono TMP" + old.getId());
                                        exerciceRepository.save(old);
                                        old.setNiveau3(newVariant);
                                        old.setDuree(secondsOf(newVariant));
                                        exerciceRepository.save(old);
                                    }
                                });
                    }
                }
                // Division : niveau 1 de 8/6/4 s à 20/15/10 s, niveau 3 de 50/40/30 s à 90/80/70 s.
                String[][] divisionRenames = {
                        {"niveau 1", "chrono 8s", "chrono 20s"},
                        {"niveau 1", "chrono 6s", "chrono 15s"},
                        {"niveau 1", "chrono 4s", "chrono 10s"},
                        {"niveau 3", "chrono 50s", "chrono 90s"},
                        {"niveau 3", "chrono 40s", "chrono 80s"},
                        {"niveau 3", "chrono 30s", "chrono 70s"}
                };
                for (String[] rename : divisionRenames) {
                    String divNiveau = rename[0];
                    String oldVariant = rename[1];
                    String newVariant = rename[2];
                    exerciceRepository
                            .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                    "Algèbre", "division", divNiveau, oldVariant)
                            .ifPresent(old -> {
                                if (exerciceRepository
                                        .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                "Algèbre", "division", divNiveau, newVariant)
                                        .isEmpty()) {
                                    old.setNiveau3("chrono TMP" + old.getId());
                                    exerciceRepository.save(old);
                                    old.setNiveau3(newVariant);
                                    old.setDuree(secondsOf(newVariant));
                                    exerciceRepository.save(old);
                                }
                            });
                }
                // Fractions niveau 1 : de 15/12/10 s à 8/7/6 s.
                String[][] fractionRenames = {
                        {"chrono 15s", "chrono 8s"},
                        {"chrono 12s", "chrono 7s"},
                        {"chrono 10s", "chrono 6s"}
                };
                for (String[] rename : fractionRenames) {
                    String oldVariant = rename[0];
                    String newVariant = rename[1];
                    exerciceRepository
                            .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                    "Algèbre", "fraction", "niveau 1", oldVariant)
                            .ifPresent(old -> {
                                if (exerciceRepository
                                        .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                                "Algèbre", "fraction", "niveau 1", newVariant)
                                        .isEmpty()) {
                                    old.setNiveau3("chrono TMP" + old.getId());
                                    exerciceRepository.save(old);
                                    old.setNiveau3(newVariant);
                                    old.setDuree(secondsOf(newVariant));
                                    exerciceRepository.save(old);
                                }
                            });
                }
                // Niveau 4 des fractions supprimé (la simplification est intégrée au niveau 3) :
                // on nettoie les éventuelles lignes restantes des bases existantes, sauf si des
                // scores y sont rattachés (clé étrangère : ne jamais perdre l'historique).
                exerciceRepository.findByMenueAndNiveau1AndNiveau2("Algèbre", "fraction", "niveau 4")
                        .stream().filter(ex -> scoreRepository.findByExerciceOrderByScoreDesc(ex).isEmpty())
                        .forEach(exerciceRepository::delete);
                // Niveau 3 des formes supprimé (simple placeholder, le niveau 2 est le plus avancé).
                exerciceRepository.findByMenueAndNiveau1AndNiveau2("Géométrie", "forme", "niveau 3")
                        .stream().filter(ex -> scoreRepository.findByExerciceOrderByScoreDesc(ex).isEmpty())
                        .forEach(exerciceRepository::delete);
                seedOperation(exerciceRepository, "Algèbre", "addition", additionVariants());
                seedOperation(exerciceRepository, "Algèbre", "soustraction", soustractionVariants());
                seedOperation(exerciceRepository, "Algèbre", "multiplication", multiplicationVariants());
                seedOperation(exerciceRepository, "Algèbre", "division", divisionVariants());
                seedOperation(exerciceRepository, "Algèbre", "fraction", fractionVariants());
                seedOperation(exerciceRepository, "Physique", "mesure", mesureVariants());
                seedOperation(exerciceRepository, "Géométrie", "forme", formeVariants());
                seedOperation(exerciceRepository, "Heure", "lire", lireVariants());
            }
            for (Exercice ex : exerciceRepository.findAll()) {
                if (ex.getDuree() == null) {
                    ex.setDuree(secondsOf(ex.getNiveau3()));
                    exerciceRepository.save(ex);
                }
            }
        };
    }

    private void seedOperation(ExerciceRepository exerciceRepository, String menue, String operation, String[][] variantsByNiveau) {
        for (int niveau = 1; niveau <= variantsByNiveau.length; niveau++) {
            int n = niveau;
            exerciceRepository
                    .findByMenueAndNiveau1AndNiveau2AndNiveau3(menue, operation, "niveau " + n, "libre")
                    .orElseGet(() -> exerciceRepository.save(new Exercice(
                            menue, operation, "niveau " + n, "libre", 0)));
            exerciceRepository
                    .findByMenueAndNiveau1AndNiveau2AndNiveau3(menue, operation, "niveau " + n, "marathon")
                    .orElseGet(() -> exerciceRepository.save(new Exercice(
                            menue, operation, "niveau " + n, "marathon", 20)));
            long chronosCount = exerciceRepository
                    .findByMenueAndNiveau1AndNiveau2(menue, operation, "niveau " + n)
                    .stream()
                    .filter(e -> e.getNiveau3().startsWith("chrono ") && !e.getNiveau3().equals("marathon"))
                    .count();
            for (String variant : variantsByNiveau[niveau - 1]) {
                if (!variant.equals("libre") && !variant.equals("marathon") && chronosCount < 3) {
                    Optional<Exercice> existing = exerciceRepository
                            .findByMenueAndNiveau1AndNiveau2AndNiveau3(
                                    menue, operation, "niveau " + n, variant);
                    if (existing.isEmpty()) {
                        exerciceRepository.save(new Exercice(
                                menue, operation, "niveau " + n, variant, secondsOf(variant)));
                        chronosCount++;
                    }
                }
            }
        }
    }

    private String[][] additionVariants() {
        return new String[][]{
                {"libre", "chrono 8s", "chrono 6s", "chrono 4s", "marathon"},
                {"libre", "chrono 18s", "chrono 16s", "chrono 14s", "marathon"},
                {"libre", "chrono 30s", "chrono 25s", "chrono 20s", "marathon"}
        };
    }

    private String[][] soustractionVariants() {
        return new String[][]{
                {"libre", "chrono 12s", "chrono 10s", "chrono 8s", "marathon"},
                {"libre", "chrono 28s", "chrono 24s", "chrono 20s", "marathon"},
                {"libre", "chrono 50s", "chrono 45s", "chrono 40s", "marathon"}
        };
    }

    private String[][] multiplicationVariants() {
        return new String[][]{
                {"libre", "chrono 6s", "chrono 4s", "chrono 2s", "marathon"},
                {"libre", "chrono 60s", "chrono 50s", "chrono 40s", "marathon"},
                {"libre", "chrono 6s", "chrono 4s", "chrono 2s", "marathon"}
        };
    }

    private String[][] divisionVariants() {
        return new String[][]{
                {"libre", "chrono 20s", "chrono 15s", "chrono 10s", "marathon"},
                {"libre", "chrono 30s", "chrono 25s", "chrono 20s", "marathon"},
                {"libre", "chrono 90s", "chrono 80s", "chrono 70s", "marathon"}
        };
    }

    private String[][] fractionVariants() {
        return new String[][]{
                {"libre", "chrono 8s", "chrono 7s", "chrono 6s", "marathon"},
                {"libre", "chrono 15s", "chrono 12s", "chrono 10s", "marathon"},
                {"libre", "chrono 20s", "chrono 15s", "chrono 12s", "marathon"}
        };
    }

    private String[][] mesureVariants() {
        return new String[][]{
                {"libre", "chrono 15s", "chrono 12s", "chrono 10s", "marathon"},
                {"libre", "chrono 20s", "chrono 15s", "chrono 12s", "marathon"},
                {"libre", "chrono 30s", "chrono 25s", "chrono 20s", "marathon"}
        };
    }

    private String[][] formeVariants() {
        return new String[][]{
                {"libre", "chrono 10s", "chrono 8s", "chrono 6s", "marathon"},
                {"libre", "chrono 10s", "chrono 8s", "chrono 6s", "marathon"}
        };
    }

    private String[][] lireVariants() {
        return new String[][]{
                {"libre", "chrono 15s", "chrono 12s", "chrono 10s", "marathon"},
                {"libre", "chrono 15s", "chrono 12s", "chrono 10s", "marathon"},
                {"libre", "chrono 15s", "chrono 12s", "chrono 10s", "marathon"},
                {"libre", "chrono 15s", "chrono 12s", "chrono 10s", "marathon"}
        };
    }

    private int secondsOf(String variant) {
        if (variant == null || variant.equals("libre")) {
            return 0;
        }
        if (variant.equals("marathon")) {
            return 20;
        }
        if (variant.startsWith("chrono ") && variant.endsWith("s")) {
            try {
                return Integer.parseInt(variant.substring("chrono ".length(), variant.length() - 1));
            } catch (NumberFormatException e) {
                return 0;
            }
        }
        return 0;
    }

    @Bean
    CommandLineRunner seedAdmin(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        return args -> {
            if (userRepository.findByLogin("admin").isEmpty()) {
                User admin = new User(
                        "admin",
                        passwordEncoder.encode("admin"),
                        "admin",
                        "admin",
                        LocalDate.of(1975, 2, 14)
                );
                admin.setLogo("/logo/logo.svg");
                userRepository.save(admin);
            }
        };
    }
}

package com.aplimath.controller;

import com.aplimath.model.Exercice;
import com.aplimath.model.Score;
import com.aplimath.model.Topic;
import com.aplimath.model.User;
import com.aplimath.repository.ExerciceRepository;
import com.aplimath.repository.ScoreRepository;
import com.aplimath.repository.TopicRepository;
import com.aplimath.repository.UserRepository;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Random;
import java.util.Set;

@Controller
public class WebController {

    private final ExerciceRepository exerciceRepository;
    private final ScoreRepository scoreRepository;
    private final TopicRepository topicRepository;
    private final UserRepository userRepository;
    private final ObjectMapper objectMapper;

    public WebController(ExerciceRepository exerciceRepository,
                         ScoreRepository scoreRepository,
                         TopicRepository topicRepository,
                         UserRepository userRepository,
                         ObjectMapper objectMapper) {
        this.exerciceRepository = exerciceRepository;
        this.scoreRepository = scoreRepository;
        this.topicRepository = topicRepository;
        this.userRepository = userRepository;
        this.objectMapper = objectMapper;
    }

    private static final String[] FORME_N1_KEYS = {"carre", "rectangle", "triangle", "cercle"};
    private static final String[] FORME_N1_LABELS = {"carré", "rectangle", "triangle", "cercle"};
    private static final String[] FORME_N1_POINTS = {
            "-70,-70 70,-70 70,70 -70,70",
            "-85,-50 85,-50 85,50 -85,50",
            "0,-70 62,50 -62,50",
            null
    };
    private static final Set<String> FORME_N1_ROTATABLE = Set.of("triangle");
    private static final String[] FORME_N2_KEYS = {
            "cercle", "carre", "rectangle", "triangle",
            "triangle-rectangle", "triangle-isocèle", "triangle-équilatéral",
            "losange", "parallélogramme", "trapèze", "ovale",
            "quadrilatère", "pentagone", "hexagone", "heptagone",
            "octogone", "ennéagone", "décagone", "hendécagone", "dodécagone"
    };
    private static final String[] FORME_N2_LABELS = {
            "cercle", "carré", "rectangle", "triangle",
            "triangle rectangle", "triangle isocèle", "triangle équilatéral",
            "losange", "parallélogramme", "trapèze", "ovale",
            "quadrilatère", "pentagone", "hexagone", "heptagone",
            "octogone", "nonagone / ennéagone", "décagone", "hendécagone", "dodécagone"
    };
    private static final String[] FORME_N2_POINTS = {
            null,
            "-70,-70 70,-70 70,70 -70,70",
            "-85,-50 85,-50 85,50 -85,50",
            "0,-75 75,60 -65,45",
            "-60,60 80,60 -60,-65",
            "0,-70 66,50 -66,50",
            "0,-70 70,51 -70,51",
            "0,-75 65,0 0,75 -65,0",
            "-80,-45 45,-45 80,45 -45,45",
            "-55,-55 55,-55 75,55 -75,55",
            null,
            "-70,-55 60,-65 75,55 -65,50",
            "0,-80 76,-25 47,65 -47,65 -76,-25",
            "0,-80 69,-40 69,40 0,80 -69,40 -69,-40",
            "0,-78 61,-49 76,17 34,70 -34,70 -76,17 -61,-49",
            "0,-80 57,-57 80,0 57,57 0,80 -57,57 -80,0 -57,-57",
            "0,-76 49,-58 75,-13 66,38 26,71 -26,71 -66,38 -75,-13 -49,-58",
            "0,-75 44,-61 71,-23 71,23 44,61 0,75 -44,61 -71,23 -71,-23 -44,-61",
            "0,-74 40,-62 67,-31 73,11 56,49 21,71 -21,71 -56,49 -73,11 -67,-31 -40,-62",
            "0,-75 38,-65 65,-38 75,0 65,38 38,65 0,75 -38,65 -65,38 -75,0 -65,-38 -38,-65"
    };
    private static final Set<String> FORME_N2_ROTATABLE = Set.of(
            "triangle", "triangle-rectangle", "triangle-isocèle", "triangle-équilatéral",
            "quadrilatère", "pentagone", "hexagone", "heptagone",
            "octogone", "ennéagone", "décagone", "hendécagone", "dodécagone");

    @GetMapping("/")
    public String index(Model model, HttpSession session) throws JsonProcessingException {
        String login = (String) session.getAttribute("userLogin");
        if (login == null) {
            return "redirect:/login";
        }
        List<Score> scores = scoreRepository.findByLoginOrderByDateDesc(login);
        Map<Exercice, List<Score>> byExercice = scores.stream().collect(
                java.util.stream.Collectors.groupingBy(Score::getExercice));
        List<Map<String, Object>> exercicesStats = new ArrayList<>();
        for (Map.Entry<Exercice, List<Score>> entry : byExercice.entrySet()) {
            Exercice exercice = entry.getKey();
            List<Score> s = entry.getValue();
            Map<String, Object> stat = new HashMap<>();
            stat.put("menue", exercice.getMenue());
            stat.put("niveau1", exercice.getNiveau1());
            stat.put("niveau2", exercice.getNiveau2());
            stat.put("niveau3", exercice.getNiveau3());
            // En marathon, le score est un nombre de bonnes réponses (sans maximum), pas une note sur 10.
            stat.put("marathon", isMarathon(exercice));
            stat.put("best", s.stream().mapToInt(Score::getScore).max().orElse(0));
            stat.put("attempts", s.size());
            stat.put("average", Math.round(s.stream().mapToInt(Score::getScore).average().orElse(0)));
            exercicesStats.add(stat);
        }
        List<Score> notesSur10 = scores.stream().filter(sc -> !isMarathon(sc.getExercice())).toList();
        List<Score> marathons = scores.stream().filter(sc -> isMarathon(sc.getExercice())).toList();
        model.addAttribute("exercicesStats", exercicesStats);
        model.addAttribute("totalAttempts", scores.size());
        model.addAttribute("totalExercices", byExercice.size());
        model.addAttribute("hasNotes", !notesSur10.isEmpty());
        model.addAttribute("bestScore", notesSur10.stream().mapToInt(Score::getScore).max().orElse(0));
        model.addAttribute("averageScore", Math.round(notesSur10.stream().mapToInt(Score::getScore).average().orElse(0)));
        model.addAttribute("hasMarathon", !marathons.isEmpty());
        model.addAttribute("bestMarathon", marathons.stream().mapToInt(Score::getScore).max().orElse(0));
        model.addAttribute("lastActivity", scores.isEmpty() ? null : scores.get(0).getDate()
                .format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")));
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "index";
    }

    private static boolean isMarathon(Exercice exercice) {
        return "marathon".equals(exercice.getNiveau3());
    }

    @GetMapping("/algebre")
    public String algebre(Model model, HttpSession session) {
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "algebre";
    }

    @GetMapping("/bd")
    public String bd(Model model, HttpSession session) {
        List<Map<String, Object>> exercices = new ArrayList<>();
        for (Exercice e : exerciceRepository.findAll()) {
            Map<String, Object> row = new HashMap<>();
            row.put("id", e.getId());
            row.put("menue", e.getMenue());
            row.put("niveau1", e.getNiveau1());
            row.put("niveau2", e.getNiveau2());
            row.put("niveau3", e.getNiveau3());
            row.put("duree", e.getDuree());
            exercices.add(row);
        }
        List<Map<String, Object>> scores = new ArrayList<>();
        for (Score s : scoreRepository.findAll()) {
            Map<String, Object> row = new HashMap<>();
            row.put("id", s.getId());
            row.put("login", s.getLogin());
            row.put("exercice", s.getExercice().getNiveau1() + " / " + s.getExercice().getNiveau2() + " / " + s.getExercice().getNiveau3());
            row.put("score", s.getScore());
            row.put("date", s.getDate() == null ? "" : s.getDate().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")));
            scores.add(row);
        }
        List<Map<String, Object>> users = new ArrayList<>();
        for (User u : userRepository.findAll()) {
            Map<String, Object> row = new HashMap<>();
            row.put("id", u.getId());
            row.put("login", u.getLogin());
            row.put("nom", u.getNom());
            row.put("prenom", u.getPrenom());
            row.put("dateNaissance", u.getDateNaissance() == null ? "" : u.getDateNaissance().format(DateTimeFormatter.ofPattern("dd/MM/yyyy")));
            row.put("logo", u.getLogo() == null ? "" : u.getLogo());
            users.add(row);
        }
        model.addAttribute("topics", topicRepository.findAll());
        model.addAttribute("exercices", exercices);
        model.addAttribute("scores", scores);
        model.addAttribute("users", users);
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "bd";
    }

    @GetMapping("/algebre/addition")
    public String addition(@RequestParam(required = false) Integer niveau,
                           Model model, HttpSession session) {
        return operationPage("Algèbre", "addition", niveau, model, session);
    }

    @GetMapping("/algebre/soustraction")
    public String soustraction(@RequestParam(required = false) Integer niveau,
                               Model model, HttpSession session) {
        return operationPage("Algèbre", "soustraction", niveau, model, session);
    }

    @GetMapping("/algebre/multiplication")
    public String multiplication(@RequestParam(required = false) Integer niveau,
                                 Model model, HttpSession session) {
        return operationPage("Algèbre", "multiplication", niveau, model, session);
    }

    @GetMapping("/algebre/division")
    public String division(@RequestParam(required = false) Integer niveau,
                           Model model, HttpSession session) {
        return operationPage("Algèbre", "division", niveau, model, session);
    }

    @GetMapping("/physique")
    public String physique(Model model, HttpSession session) {
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "physique";
    }

    @GetMapping("/geometrie")
    public String geometrie(Model model, HttpSession session) {
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "geometrie";
    }

    @GetMapping("/geometrie/forme")
    public String forme(@RequestParam(required = false) Integer niveau,
                        Model model, HttpSession session) {
        String view = operationPage("Géométrie", "forme", niveau, model, session);
        model.addAttribute("formeN1Labels", List.of(FORME_N1_LABELS));
        model.addAttribute("formeN2Labels", List.of(FORME_N2_LABELS));
        return view;
    }

    @GetMapping("/heure")
    public String heure(Model model, HttpSession session) {
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "heure";
    }

    @GetMapping("/heure/lire")
    public String lire(@RequestParam(required = false) Integer niveau,
                       Model model, HttpSession session) {
        return operationPage("Heure", "lire", niveau, model, session);
    }

    private String operationPageBase(String menue) {
        return switch (menue) {
            case "Algèbre" -> "/algebre/";
            case "Géométrie" -> "/geometrie/";
            default -> "/heure/";
        };
    }

    private String operationPage(String menue, String operation, Integer niveau, Model model, HttpSession session) {
        if (niveau == null) {
            return "redirect:" + operationPageBase(menue) + operation + "?niveau=1";
        }
        if (niveau < 1 || niveau > 4) {
            niveau = 1;
        }
        model.addAttribute("selectedNiveau", niveau);
        model.addAttribute("results", results(session, menue, operation));
        Object lastResult = session.getAttribute("lastResult");
        if (lastResult != null) {
            session.removeAttribute("lastResult");
        }
        model.addAttribute("lastResult", lastResult);
        model.addAttribute("leaderboards", leaderboards(session, menue, operation));
        model.addAttribute("chronos", chronos(menue, operation));
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return operation;
    }

    @PostMapping("/algebre/addition/chrono/{id}")
    public String saveChronoAddition(@PathVariable Long id,
                                     @RequestParam int duree,
                                     @RequestParam(required = false, defaultValue = "1") int niveau,
                                     HttpSession session) {
        return saveChrono("addition", id, duree, niveau, session);
    }

    @PostMapping("/algebre/soustraction/chrono/{id}")
    public String saveChronoSoustraction(@PathVariable Long id,
                                         @RequestParam int duree,
                                         @RequestParam(required = false, defaultValue = "1") int niveau,
                                         HttpSession session) {
        return saveChrono("soustraction", id, duree, niveau, session);
    }

    @PostMapping("/algebre/multiplication/chrono/{id}")
    public String saveChronoMultiplication(@PathVariable Long id,
                                           @RequestParam int duree,
                                           @RequestParam(required = false, defaultValue = "1") int niveau,
                                           HttpSession session) {
        return saveChrono("multiplication", id, duree, niveau, session);
    }

    @PostMapping("/algebre/division/chrono/{id}")
    public String saveChronoDivision(@PathVariable Long id,
                                     @RequestParam int duree,
                                     @RequestParam(required = false, defaultValue = "1") int niveau,
                                     HttpSession session) {
        return saveChrono("division", id, duree, niveau, session);
    }

    private String saveChrono(String operation, Long id, int duree, int niveau, HttpSession session) {
        String login = (String) session.getAttribute("userLogin");
        String back = "redirect:/algebre/" + operation + "?niveau=" + (niveau >= 1 && niveau <= 3 ? niveau : 1);
        if (!"admin".equals(login)) {
            return back;
        }
        Optional<Exercice> target = exerciceRepository.findById(id);
        if (target.isEmpty()) {
            return back;
        }
        Exercice exercice = target.get();
        if (duree < 1 || duree > 59) {
            return back;
        }
        String newVariant = "chrono " + duree + "s";
        boolean duplicate = exerciceRepository.findByMenueAndNiveau1AndNiveau2AndNiveau3(
                        exercice.getMenue(), exercice.getNiveau1(), exercice.getNiveau2(), newVariant)
                .isPresent();
        if (duplicate) {
            return back;
        }
        exercice.setNiveau3("chrono TMP" + exercice.getId());
        exercice.setDuree(duree);
        exerciceRepository.save(exercice);
        exercice.setNiveau3(newVariant);
        exerciceRepository.save(exercice);
        return back;
    }

    @PostMapping("/algebre/addition/result")
    public String saveResultAddition(@RequestParam int niveau,
                                     @RequestParam String mode,
                                     @RequestParam int seconde,
                                     @RequestParam int correct,
                                     HttpSession session) {
        return saveResult("Algèbre", "addition", "algebre", niveau, mode, seconde, correct, session);
    }

    @PostMapping("/algebre/soustraction/result")
    public String saveResultSoustraction(@RequestParam int niveau,
                                         @RequestParam String mode,
                                         @RequestParam int seconde,
                                         @RequestParam int correct,
                                         HttpSession session) {
        return saveResult("Algèbre", "soustraction", "algebre", niveau, mode, seconde, correct, session);
    }

    @PostMapping("/algebre/multiplication/result")
    public String saveResultMultiplication(@RequestParam int niveau,
                                           @RequestParam String mode,
                                           @RequestParam int seconde,
                                           @RequestParam int correct,
                                           HttpSession session) {
        return saveResult("Algèbre", "multiplication", "algebre", niveau, mode, seconde, correct, session);
    }

    @PostMapping("/algebre/division/result")
    public String saveResultDivision(@RequestParam int niveau,
                                     @RequestParam String mode,
                                     @RequestParam int seconde,
                                     @RequestParam int correct,
                                     HttpSession session) {
        return saveResult("Algèbre", "division", "algebre", niveau, mode, seconde, correct, session);
    }

    @PostMapping("/geometrie/forme/result")
    public String saveResultForme(@RequestParam int niveau,
                                  @RequestParam String mode,
                                  @RequestParam int seconde,
                                  @RequestParam int correct,
                                  HttpSession session) {
        return saveResult("Géométrie", "forme", "geometrie", niveau, mode, seconde, correct, session);
    }

    @PostMapping("/heure/lire/result")
    public String saveResultLire(@RequestParam int niveau,
                                 @RequestParam String mode,
                                 @RequestParam int seconde,
                                 @RequestParam int correct,
                                 HttpSession session) {
        return saveResult("Heure", "lire", "heure", niveau, mode, seconde, correct, session);
    }

    private String saveResult(String menue, String operation, String redirectBase, int niveau, String mode, int seconde, int correct,
                              HttpSession session) {
        String login = (String) session.getAttribute("userLogin");
        if (login == null) {
            return "redirect:/login";
        }
        String variant = mode.equals("marathon") ? "marathon"
                : mode.equals("chrono") ? "chrono " + seconde + "s" : "libre";
        exercice(menue, operation, niveau, variant)
                .ifPresent(exercice -> {
                    Score saved = scoreRepository.save(new Score(login, exercice, correct, LocalDateTime.now()));
                    if (mode.equals("marathon")) {
                        int rank = runRank(exercice, saved);
                        Map<String, Object> last = new HashMap<>();
                        last.put("score", correct);
                        last.put("rank", rank);
                        last.put("niveau", niveau);
                        session.setAttribute("lastResult", last);
                    }
                });
        return "redirect:/" + redirectBase + "/" + operation + "?niveau=" + niveau;
    }

    private int runRank(Exercice exercice, Score target) {
        int rank = 0;
        for (Score s : scoreRepository.findByExerciceOrderByScoreDescDateAsc(exercice)) {
            rank++;
            if (s.getId().equals(target.getId())) {
                return rank;
            }
        }
        return rank;
    }

    private Optional<Exercice> exercice(String menue, String niveau1, int niveau, String variant) {
        return exerciceRepository.findByMenueAndNiveau1AndNiveau2AndNiveau3(
                menue, niveau1, "niveau " + niveau, variant);
    }

    private Map<String, Integer> results(HttpSession session, String menue, String operation) {
        String login = (String) session.getAttribute("userLogin");
        Map<String, Integer> results = new HashMap<>();
        if (login == null) {
            return results;
        }
        for (int niveau = 1; niveau <= 4; niveau++) {
            int n = niveau;
            for (Exercice exercice : exerciceRepository.findByMenueAndNiveau1AndNiveau2(
                    menue, operation, "niveau " + n)) {
                String variant = exercice.getNiveau3();
                int s = exercice.getDuree() != null ? exercice.getDuree() : secondsOfVariant(variant);
                String type = variant.equals("marathon") ? "marathon" : variant.startsWith("chrono") ? "chrono" : "libre";
                scoreRepository.findFirstByLoginAndExerciceOrderByScoreDesc(login, exercice)
                        .ifPresent(score -> results.put(n + "-" + type + "-" + s, score.getScore()));
            }
        }
        return results;
    }

    private Map<String, List<Map<String, Object>>> chronos(String menue, String operation) {
        Map<String, List<Map<String, Object>>> out = new HashMap<>();
        for (int niveau = 1; niveau <= 4; niveau++) {
            int n = niveau;
            List<Map<String, Object>> list = new ArrayList<>();
            for (Exercice exercice : exerciceRepository.findByMenueAndNiveau1AndNiveau2(
                    menue, operation, "niveau " + n)) {
                int s = exercice.getDuree() != null ? exercice.getDuree() : secondsOfVariant(exercice.getNiveau3());
                if (s > 0 && !exercice.getNiveau3().equals("marathon")) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", exercice.getId());
                    row.put("duree", s);
                    list.add(row);
                }
            }
            list.sort(Comparator.comparingInt((Map<String, Object> m) -> (Integer) m.get("duree")).reversed());
            out.put(String.valueOf(niveau), list);
        }
        return out;
    }

    private int secondsOfVariant(String variant) {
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

    private Map<String, Map<String, Object>> leaderboards(HttpSession session, String menue, String operation) {
        String login = (String) session.getAttribute("userLogin");
        Map<String, Map<String, Object>> out = new HashMap<>();
        for (int niveau = 1; niveau <= 4; niveau++) {
            Map<String, Object> info = new HashMap<>();
            info.put("top", List.of());
            info.put("userPos", 0);
            info.put("userBest", 0);
            exercice(menue, operation, niveau, "marathon").ifPresent(ex -> {
                List<Score> runs = scoreRepository.findByExerciceOrderByScoreDescDateAsc(ex);
                List<Map<String, Object>> top = new ArrayList<>();
                int userPos = 0;
                int userBest = 0;
                int pos = 0;
                for (Score s : runs) {
                    pos++;
                    if (top.size() < 10) {
                        Map<String, Object> row = new HashMap<>();
                        row.put("rank", pos);
                        row.put("login", s.getLogin());
                        row.put("score", s.getScore());
                        row.put("date", s.getDate().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")));
                        top.add(row);
                    }
                    if (userPos == 0 && s.getLogin().equals(login)) {
                        userPos = pos;
                        userBest = s.getScore();
                    }
                }
                info.put("top", top);
                info.put("userPos", userPos);
                info.put("userBest", userBest);
            });
            out.put(String.valueOf(niveau), info);
        }
        return out;
    }

    @GetMapping("/algebre/addition/exercice")
    public String additionExercice(@RequestParam int niveau,
                                   @RequestParam String mode,
                                   @RequestParam(defaultValue = "4") int seconde,
                                   Model model,
                                   HttpSession session) throws JsonProcessingException {
        return operationExercice("addition", "+", niveau, mode, seconde, null, null, model, session);
    }

    @GetMapping("/algebre/soustraction/exercice")
    public String soustractionExercice(@RequestParam int niveau,
                                       @RequestParam String mode,
                                       @RequestParam(defaultValue = "4") int seconde,
                                       Model model,
                                       HttpSession session) throws JsonProcessingException {
        return operationExercice("soustraction", "-", niveau, mode, seconde, null, null, model, session);
    }

    @GetMapping("/algebre/multiplication/exercice")
    public String multiplicationExercice(@RequestParam int niveau,
                                         @RequestParam String mode,
                                         @RequestParam(defaultValue = "4") int seconde,
                                         @RequestParam(required = false) Integer a,
                                         @RequestParam(required = false) Integer b,
                                         Model model,
                                         HttpSession session) throws JsonProcessingException {
        return operationExercice("multiplication", "×", niveau, mode, seconde, a, b, model, session);
    }

    @GetMapping("/algebre/division/exercice")
    public String divisionExercice(@RequestParam int niveau,
                                   @RequestParam String mode,
                                   @RequestParam(defaultValue = "4") int seconde,
                                   @RequestParam(required = false) Integer a,
                                   @RequestParam(required = false) Integer b,
                                   Model model,
                                   HttpSession session) throws JsonProcessingException {
        // Le choix manuel de a et b (debug) est réservé à l'admin, et b doit être non nul.
        boolean custom = "admin".equals(session.getAttribute("userLogin"))
                && a != null && b != null && a >= 0 && b >= 1;
        return operationExercice("division", "÷", niveau, mode, seconde,
                custom ? a : null, custom ? b : null, model, session);
    }

    @GetMapping("/geometrie/forme/exercice")
    public String formeExercice(@RequestParam int niveau,
                                @RequestParam String mode,
                                @RequestParam(defaultValue = "4") int seconde,
                                Model model,
                                HttpSession session) throws JsonProcessingException {
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        boolean advanced = niveau >= 2;
        String[] shapeKeys = advanced ? FORME_N2_KEYS : FORME_N1_KEYS;
        String[] shapeLabels = advanced ? FORME_N2_LABELS : FORME_N1_LABELS;
        String[] shapePoints = advanced ? FORME_N2_POINTS : FORME_N1_POINTS;
        Set<String> rotatable = advanced ? FORME_N2_ROTATABLE : FORME_N1_ROTATABLE;
        Random random = new Random();
        int count = marathon ? 100 : 10;
        List<Map<String, Object>> questions = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            int shape = random.nextInt(shapeKeys.length);
            int rotation = rotatable.contains(shapeKeys[shape]) ? random.nextInt(360) : 0;
            List<String> choices;
            int answer;
            if (advanced) {
                choices = new ArrayList<>();
                choices.add(shapeLabels[shape]);
                List<Integer> others = new ArrayList<>();
                for (int j = 0; j < shapeKeys.length; j++) {
                    if (j != shape) {
                        others.add(j);
                    }
                }
                Collections.shuffle(others, random);
                for (int j = 0; j < 3; j++) {
                    choices.add(shapeLabels[others.get(j)]);
                }
                Collections.shuffle(choices, random);
                answer = choices.indexOf(shapeLabels[shape]);
            } else {
                choices = new ArrayList<>(List.of(shapeLabels));
                answer = shape;
            }
            Map<String, Object> question = new HashMap<>();
            question.put("shape", shapeKeys[shape]);
            question.put("points", shapePoints[shape]);
            question.put("rotation", rotation);
            question.put("sides", shapePoints[shape] == null ? 0 : shapePoints[shape].trim().split("\\s+").length);
            question.put("choices", choices);
            question.put("answer", answer);
            questions.add(question);
        }
        if (marathon) {
            mode = "chrono";
            seconde = 20;
        }
        model.addAttribute("marathon", marathon);
        model.addAttribute("questionsJson", objectMapper.writeValueAsString(questions));
        model.addAttribute("shapeLabels", shapeLabels);
        model.addAttribute("mode", mode);
        model.addAttribute("seconde", seconde);
        model.addAttribute("niveau", niveau);
        model.addAttribute("operation", "forme");
        model.addAttribute("title", "Reconnaître les formes");
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "exercice-forme";
    }

    @GetMapping("/heure/lire/exercice")
    public String lireExercice(@RequestParam int niveau,
                               @RequestParam String mode,
                               @RequestParam(defaultValue = "4") int seconde,
                               Model model,
                               HttpSession session) throws JsonProcessingException {
        if (niveau < 1 || niveau > 4) {
            niveau = 1;
        }
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        Random random = new Random();
        int count = marathon ? 100 : 10;
        int minuteStep = niveau == 2 ? 1 : 5;
        List<Map<String, Object>> questions = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            int h = 1 + random.nextInt(12);
            int m = minuteStep * random.nextInt(60 / minuteStep);
            if (niveau == 3 || niveau == 4) {
                questions.add(Map.of("h", h, "m", m));
            } else {
                String correct = timeLabel(h, m);
                Set<String> used = new HashSet<>();
                used.add(correct);
                while (used.size() < 4) {
                    int hh = 1 + random.nextInt(12);
                    int mm = minuteStep * random.nextInt(60 / minuteStep);
                    used.add(timeLabel(hh, mm));
                }
                List<String> choices = new ArrayList<>(used);
                Collections.shuffle(choices, random);
                int answer = choices.indexOf(correct);
                questions.add(Map.of("h", h, "m", m, "choices", choices, "answer", answer));
            }
        }
        if (marathon) {
            mode = "chrono";
            seconde = 20;
        }
        model.addAttribute("marathon", marathon);
        model.addAttribute("saisie", niveau == 3);
        model.addAttribute("placer", niveau == 4);
        model.addAttribute("questionsJson", objectMapper.writeValueAsString(questions));
        model.addAttribute("mode", mode);
        model.addAttribute("seconde", seconde);
        model.addAttribute("niveau", niveau);
        model.addAttribute("operation", "lire");
        model.addAttribute("title", "Lire l'heure");
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "exercice-lire";
    }

    private String timeLabel(int h, int m) {
        return h + " h " + String.format("%02d", m);
    }

    private String operationExercice(String operation, String sign, int niveau, String mode, int seconde,
                                     Integer customA, Integer customB,
                                     Model model, HttpSession session) throws JsonProcessingException {
        if (niveau < 1 || niveau > 3) {
            niveau = 1;
        }
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        Random random = new Random();
        int count = marathon ? 100 : 10;
        List<Map<String, Object>> questions = new ArrayList<>();
        if (operation.equals("multiplication")) {
            boolean custom = customA != null && customB != null;
            for (int i = 0; i < count; i++) {
                int a = custom ? customA
                        : niveau == 1 ? 2 + random.nextInt(8)
                        : niveau == 2 ? 10 + random.nextInt(90)
                        : 100 + random.nextInt(900);
                int b = custom ? customB : 2 + random.nextInt(8);
                List<Map<String, Integer>> parts = new ArrayList<>();
                int power = 1;
                int tmp = a;
                while (tmp > 0) {
                    int digit = tmp % 10;
                    int placeValue = digit * power;
                    if (niveau > 1) {
                        parts.add(Map.of("v", placeValue, "p", placeValue * b));
                    }
                    power *= 10;
                    tmp /= 10;
                }
                int answer = a * b;
                questions.add(Map.of("a", a, "b", b, "parts", parts, "answer", answer));
            }
        } else if (operation.equals("division")) {
            boolean custom = customA != null && customB != null;
            for (int i = 0; i < count; i++) {
                int a;
                int b;
                if (custom) {
                    a = customA;
                    b = customB;
                } else if (niveau == 1) {
                    // Table de multiplication à l'envers : division exacte.
                    b = 2 + random.nextInt(8);
                    a = b * (2 + random.nextInt(8));
                } else {
                    b = 2 + random.nextInt(8);
                    int min = niveau == 2 ? 10 : 100;
                    int max = niveau == 2 ? 100 : 1000;
                    // Le quotient doit être au moins b pour éviter les divisions triviales.
                    a = Math.max(min, b * b) + random.nextInt(max - Math.max(min, b * b));
                }
                int q = a / b;
                int r = a % b;
                // Au niveau 1 (hors debug), le reste vaut toujours 0 : on ne le demande pas.
                boolean reste = custom || niveau > 1;
                questions.add(Map.of("a", a, "b", b, "q", q, "r", r, "reste", reste));
            }
        } else {
            int max = (int) Math.pow(10, niveau);
            int min = (niveau == 1) ? 0 : (int) Math.pow(10, niveau - 1);
            for (int i = 0; i < count; i++) {
                int a = min + random.nextInt(max - min);
                int b = min + random.nextInt(max - min);
                if (sign.equals("-") && b > a) {
                    int tmp = a;
                    a = b;
                    b = tmp;
                }
                int answer = sign.equals("-") ? a - b : a + b;
                questions.add(Map.of("a", a, "b", b, "answer", answer));
            }
        }
        if (marathon) {
            mode = "chrono";
            seconde = 20;
        }
        model.addAttribute("marathon", marathon);
        model.addAttribute("questionsJson", objectMapper.writeValueAsString(questions));
        model.addAttribute("mode", mode);
        model.addAttribute("seconde", seconde);
        model.addAttribute("niveau", niveau);
        model.addAttribute("operation", operation);
        model.addAttribute("sign", sign);
        model.addAttribute("title", "Exercice de " + operation);
        model.addAttribute("leaderboard", leaderboard(session, niveau, operation));
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return switch (operation) {
            case "multiplication" -> "exercice-multiplication";
            case "division" -> "exercice-division";
            default -> "exercice";
        };
    }

    private Map<String, Object> leaderboard(HttpSession session, int niveau, String operation) {
        String login = (String) session.getAttribute("userLogin");
        Map<String, Object> info = new HashMap<>();
        info.put("top", List.of());
        info.put("userPos", 0);
        exercice("Algèbre", operation, niveau, "marathon").ifPresent(ex -> {
            List<Score> runs = scoreRepository.findByExerciceOrderByScoreDescDateAsc(ex);
            List<Map<String, Object>> top = new ArrayList<>();
            int userPos = 0;
            int pos = 0;
            for (Score s : runs) {
                pos++;
                if (top.size() < 10) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("rank", pos);
                    row.put("login", s.getLogin());
                    row.put("score", s.getScore());
                    row.put("date", s.getDate().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")));
                    top.add(row);
                }
                if (userPos == 0 && s.getLogin().equals(login)) {
                    userPos = pos;
                }
            }
            info.put("top", top);
            info.put("userPos", userPos);
        });
        return info;
    }
}

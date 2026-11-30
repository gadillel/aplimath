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

import java.math.BigDecimal;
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
import java.util.function.Function;
import java.util.function.Supplier;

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
            // Liste triée par date décroissante : le premier score daté est le plus récent.
            java.time.LocalDateTime derniere = s.stream().map(Score::getDate)
                    .filter(java.util.Objects::nonNull).findFirst().orElse(null);
            stat.put("derniereDate", derniere);
            stat.put("derniereFois", derniere == null ? "" : derniere.format(DATE_HEURE));
            exercicesStats.add(stat);
        }
        exercicesStats.sort(java.util.Comparator.comparing(
                (Map<String, Object> st) -> (java.time.LocalDateTime) st.get("derniereDate"),
                java.util.Comparator.nullsLast(java.util.Comparator.reverseOrder())));
        exercicesStats.forEach(st -> st.remove("derniereDate"));
        // Historique : chaque exercice fait, du plus récent au plus ancien.
        List<Map<String, Object>> historique = new ArrayList<>();
        for (Score sc : scores) {
            Map<String, Object> h = new HashMap<>();
            h.put("jour", sc.getDate() == null ? "" : sc.getDate().format(JOUR));
            h.put("heure", sc.getDate() == null ? "" : sc.getDate().format(HEURE));
            h.put("menue", sc.getExercice().getMenue());
            h.put("niveau1", sc.getExercice().getNiveau1());
            h.put("niveau2", sc.getExercice().getNiveau2());
            h.put("niveau3", sc.getExercice().getNiveau3());
            h.put("marathon", isMarathon(sc.getExercice()));
            h.put("score", sc.getScore());
            historique.add(h);
        }
        model.addAttribute("historique", historique);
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
        model.addAttribute("lastActivity", scores.isEmpty() || scores.get(0).getDate() == null ? null
                : scores.get(0).getDate().format(DATE_HEURE));
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "index";
    }

    private static final DateTimeFormatter DATE_HEURE = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final DateTimeFormatter JOUR =
            DateTimeFormatter.ofPattern("EEE dd/MM/yyyy", java.util.Locale.FRENCH);
    private static final DateTimeFormatter HEURE = DateTimeFormatter.ofPattern("HH:mm");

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

    @GetMapping("/algebre/fraction")
    public String fraction(@RequestParam(required = false) Integer niveau,
                           Model model, HttpSession session) {
        if (niveau != null && (niveau < 1 || niveau > 3)) {
            niveau = 1;
        }
        return operationPage("Algèbre", "fraction", niveau, model, session);
    }

    @GetMapping("/algebre/fraction/lecon")
    public String leconFraction(@RequestParam(defaultValue = "1") int niveau, Model model, HttpSession session) {
        if (niveau < 1 || niveau > 3) {
            niveau = 1;
        }
        return lecon("fraction", niveau, model, session);
    }

    @GetMapping("/algebre/fraction/exercice")
    public String fractionExercice(@RequestParam int niveau,
                                   @RequestParam String mode,
                                   @RequestParam(defaultValue = "4") int seconde,
                                   Model model,
                                   HttpSession session) throws JsonProcessingException {
        if (niveau < 1 || niveau > 3) {
            niveau = 1;
        }
        int niveauFinal = niveau;
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        Random random = new Random();
        int count = marathon ? 100 : 10;
        List<Map<String, Object>> questions = new ArrayList<>();
        List<String> recentes = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            questions.add(questionSansRepetition(recentes, () -> fractionQuestion(niveauFinal, random), this::fractionCle));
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
        model.addAttribute("operation", "fraction");
        model.addAttribute("title", "Exercice de fractions");
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "exercice-fraction";
    }

    /**
     * Niveau 1 : une tarte coupée en 2, 3 ou 4 parts, n coloriées ; l'élève écrit n au-dessus de d (k = "lire").
     * Niveau 2 : même tarte, l'élève écrit le numérateur et le dénominateur ("den" = true).
     * Niveau 3 : a/da + b/db avec des dénominateurs 2, 3 ou 4 (k = "addition") ; "answer"/"d" est le résultat
     * au plus petit dénominateur commun, mais l'élève peut donner n'importe quelle fraction égale (non simplifiée).
     * La simplification est demandée si le résultat est simplifiable ("simplifiable"), mais aussi si l'élève
     * écrit le résultat sous une forme réductible (10/8 pour 5/4) : "sn"/"sd" est alors la fraction
     * irréductible ("sd" = 1 pour un entier, à écrire dans une seule case).
     */
    private Map<String, Object> fractionQuestion(int niveau, Random random) {
        Map<String, Object> q = new HashMap<>();
        if (niveau <= 2) {
            int d = 2 + random.nextInt(3);
            int n = 1 + random.nextInt(d - 1);
            q.put("k", "lire");
            // Niveau 2 : le dénominateur est aussi à écrire.
            q.put("den", niveau == 2);
            q.put("n", n);
            q.put("d", d);
            q.put("answer", n);
        } else {
            // Niveau 3 : a/da + b/db avec da, db parmi 2, 3, 4 et chaque fraction strictement inférieure à 1.
            // Dénominateurs différents : l'élève doit d'abord transformer les deux fractions.
            int da = 2 + random.nextInt(3);
            int db;
            do {
                db = 2 + random.nextInt(3);
            } while (db == da);
            // Jamais de fraction égale à 1 (2/2, 3/3, 4/4) : le calcul serait évident.
            int a = 1 + random.nextInt(da - 1);
            int b = 1 + random.nextInt(db - 1);
            // Résultat de référence au plus petit dénominateur commun ; toute fraction égale est acceptée.
            int den = da * db / pgcd(da, db);
            int somme = a * (den / da) + b * (den / db);
            int g = pgcd(somme, den);
            q.put("k", "addition");
            q.put("a", a);
            q.put("da", da);
            q.put("b", b);
            q.put("db", db);
            q.put("answer", somme);
            q.put("d", den);
            // La simplification est demandée si le résultat se simplifie, mais aussi si l'élève
            // écrit le résultat sous une forme réductible (10/8 pour 5/4, cf. simplifiableEffectif).
            // "sd" = 1 : le résultat est un nombre entier (une seule case à remplir).
            q.put("simplifiable", g > 1);
            q.put("sn", somme / g);
            q.put("sd", den / g);
        }
        return q;
    }

    private static int pgcd(int a, int b) {
        return b == 0 ? a : pgcd(b, a % b);
    }

    /**
     * Clé d'identité d'une question de fraction : n/d (+ den) pour la tarte, a/da + b/db pour le
     * niveau 3 (les deux termes triés, l'addition étant commutative).
     */
    private String fractionCle(Map<String, Object> q) {
        if ("addition".equals(q.get("k"))) {
            int a = (int) q.get("a");
            int da = (int) q.get("da");
            int b = (int) q.get("b");
            int db = (int) q.get("db");
            if (da > db || (da == db && a > b)) {
                int t = a;
                a = b;
                b = t;
                t = da;
                da = db;
                db = t;
            }
            return "addition:" + a + "/" + da + "+" + b + "/" + db;
        }
        return "lire:" + q.get("n") + "/" + q.get("d") + (Boolean.TRUE.equals(q.get("den")) ? ":den" : "");
    }

    /**
     * Tire une question sans reproposer la précédente ni celle d'avant : garde en mémoire les 3 dernières
     * questions (clés) et relance tant que la question tirée est identique à l'une des 2 dernières.
     * L'abandon après 50 essais évite une boucle infinie quand très peu de questions distinctes existent.
     */
    private Map<String, Object> questionSansRepetition(List<String> recentes,
                                                       Supplier<Map<String, Object>> generateur,
                                                       Function<Map<String, Object>, String> cle) {
        Map<String, Object> question;
        String c;
        int essais = 0;
        do {
            question = generateur.get();
            c = cle.apply(question);
            essais++;
        } while (essais < 50 && estDansLesDeuxDernieres(recentes, c));
        recentes.add(c);
        if (recentes.size() > 3) {
            recentes.remove(0);
        }
        return question;
    }

    /** Vrai si la clé est celle de la dernière question tirée ou de celle d'avant (mémoire des 3 dernières). */
    private boolean estDansLesDeuxDernieres(List<String> recentes, String cle) {
        int taille = recentes.size();
        return (taille >= 1 && cle.equals(recentes.get(taille - 1)))
                || (taille >= 2 && cle.equals(recentes.get(taille - 2)));
    }

    @GetMapping("/physique")
    public String physique(Model model, HttpSession session) {
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "physique";
    }

    // Centrale nucléaire : schéma animé (réacteur, générateur de vapeur, turbine, alternateur, ligne THT).
    @GetMapping("/physique/nucleaire")
    public String nucleaire(@RequestParam(required = false) String onglet, Model model, HttpSession session) {
        // Onglets : « apprendre » (sans score ni conséquence) ou « jeu1 » (jeu niveau 1, éliminé à 0 point)
        model.addAttribute("onglet", "jeu1".equals(onglet) ? "jeu1" : "apprendre");
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "nucleaire";
    }

    @GetMapping("/physique/mesure")
    public String mesure(@RequestParam(required = false) Integer niveau,
                         Model model, HttpSession session) {
        return operationPage("Physique", "mesure", niveau, model, session);
    }

    @GetMapping("/physique/mesure/lecon")
    public String leconMesure(@RequestParam(defaultValue = "1") int niveau, Model model, HttpSession session) {
        return lecon("mesure", niveau, model, session);
    }

    @PostMapping("/physique/mesure/result")
    public String saveResultMesure(@RequestParam int niveau,
                                   @RequestParam String mode,
                                   @RequestParam int seconde,
                                   @RequestParam int correct,
                                   HttpSession session) {
        return saveResult("Physique", "mesure", "physique", niveau, mode, seconde, correct, session);
    }

    // Unités de mesure : symbole -> puissance de 10 par rapport à l'unité principale (m, g, L).
    private static final String[] MESURE_GRANDEURS = {"Longueur", "Masse", "Contenance"};
    private static final String[][][] MESURE_UNITES = {
            {{"km", "3"}, {"hm", "2"}, {"dam", "1"}, {"m", "0"}, {"dm", "-1"}, {"cm", "-2"}, {"mm", "-3"}},
            {{"t", "6"}, {"kg", "3"}, {"hg", "2"}, {"dag", "1"}, {"g", "0"}, {"dg", "-1"}, {"cg", "-2"}, {"mg", "-3"}},
            {{"hL", "2"}, {"daL", "1"}, {"L", "0"}, {"dL", "-1"}, {"cL", "-2"}, {"mL", "-3"}}
    };
    // Niveau 1 : conversions usuelles d'une grande unité vers une plus petite (grandeur, de, vers).
    private static final String[][] MESURE_N1 = {
            {"0", "km", "m"}, {"0", "m", "cm"}, {"0", "m", "mm"}, {"0", "cm", "mm"}, {"0", "m", "dm"},
            {"1", "kg", "g"}, {"1", "t", "kg"}, {"1", "g", "mg"},
            {"2", "L", "mL"}, {"2", "L", "cL"}, {"2", "L", "dL"}, {"2", "hL", "L"}
    };

    @GetMapping("/physique/mesure/exercice")
    public String mesureExercice(@RequestParam int niveau,
                                 @RequestParam String mode,
                                 @RequestParam(defaultValue = "4") int seconde,
                                 Model model,
                                 HttpSession session) throws JsonProcessingException {
        if (niveau < 1 || niveau > 3) {
            niveau = 1;
        }
        int niveauFinal = niveau;
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        Random random = new Random();
        int count = marathon ? 100 : 10;
        List<Map<String, Object>> questions = new ArrayList<>();
        List<String> recentes = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            questions.add(questionSansRepetition(recentes, () -> mesureQuestion(niveauFinal, random),
                    q -> q.get("from") + "->" + q.get("to") + ":" + q.get("v")));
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
        model.addAttribute("operation", "mesure");
        model.addAttribute("title", "Conversions de mesures");
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "exercice-mesure";
    }

    /**
     * Une conversion : niveau 1 conversions usuelles (5 L en mL), niveau 2 toutes les unités
     * avec résultat entier (dans les deux sens), niveau 3 avec des nombres décimaux (2,5 km en m, 250 cL en L).
     */
    private Map<String, Object> mesureQuestion(int niveau, Random random) {
        int g;
        String from;
        String to;
        BigDecimal value;
        if (niveau == 1) {
            String[] pair = MESURE_N1[random.nextInt(MESURE_N1.length)];
            g = Integer.parseInt(pair[0]);
            from = pair[1];
            to = pair[2];
            value = BigDecimal.valueOf(1 + random.nextInt(9));
        } else {
            g = random.nextInt(MESURE_UNITES.length);
            String[][] unites = MESURE_UNITES[g];
            int maxDiff = niveau == 2 ? 4 : 3;
            int a;
            int b;
            do {
                a = random.nextInt(unites.length);
                b = random.nextInt(unites.length);
            } while (a == b || Math.abs(Integer.parseInt(unites[a][1]) - Integer.parseInt(unites[b][1])) > maxDiff);
            // a : unité la plus grande, b : la plus petite
            if (Integer.parseInt(unites[a][1]) < Integer.parseInt(unites[b][1])) {
                int t = a;
                a = b;
                b = t;
            }
            int diff = Integer.parseInt(unites[a][1]) - Integer.parseInt(unites[b][1]);
            boolean versPetite = random.nextBoolean();
            from = versPetite ? unites[a][0] : unites[b][0];
            to = versPetite ? unites[b][0] : unites[a][0];
            if (niveau == 2) {
                // Vers la plus grande unité, on part d'un multiple pour que le résultat soit entier.
                value = versPetite ? BigDecimal.valueOf(1 + random.nextInt(99))
                        : BigDecimal.valueOf(1 + random.nextInt(99)).scaleByPowerOfTen(diff);
            } else {
                // Vers la plus petite : un décimal à un chiffre après la virgule ; vers la plus grande : un entier quelconque.
                int dixiemes = 10 * (1 + random.nextInt(9)) + 1 + random.nextInt(9); // 1,1 à 9,9 sans nombre rond
                value = versPetite ? BigDecimal.valueOf(dixiemes, 1)
                        : BigDecimal.valueOf(1 + random.nextInt(999));
            }
        }
        int expFrom = mesureExposant(g, from);
        int expTo = mesureExposant(g, to);
        BigDecimal answer = value.scaleByPowerOfTen(expFrom - expTo).stripTrailingZeros();
        Map<String, Object> q = new HashMap<>();
        q.put("grandeur", MESURE_GRANDEURS[g]);
        q.put("v", mesureTexte(value));
        q.put("from", from);
        q.put("to", to);
        q.put("answer", answer.toPlainString());
        q.put("answerText", mesureTexte(answer));
        return q;
    }

    private int mesureExposant(int g, String unite) {
        for (String[] u : MESURE_UNITES[g]) {
            if (u[0].equals(unite)) {
                return Integer.parseInt(u[1]);
            }
        }
        throw new IllegalArgumentException(unite);
    }

    /** Écriture française : virgule décimale et espace entre les milliers (2 500 ; 0,25). */
    private String mesureTexte(BigDecimal n) {
        String plain = n.stripTrailingZeros().toPlainString();
        String ent = plain.contains(".") ? plain.substring(0, plain.indexOf('.')) : plain;
        String dec = plain.contains(".") ? plain.substring(plain.indexOf('.') + 1) : "";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < ent.length(); i++) {
            if (i > 0 && (ent.length() - i) % 3 == 0) {
                sb.append('\u202F');
            }
            sb.append(ent.charAt(i));
        }
        return dec.isEmpty() ? sb.toString() : sb + "," + dec;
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
        // Les formes n'ont que deux niveaux : 1 (simples) et 2 (avancées).
        if (niveau != null && (niveau < 1 || niveau > 2)) {
            niveau = 2;
        }
        String view = operationPage("Géométrie", "forme", niveau, model, session);
        model.addAttribute("formeN1Labels", List.of(FORME_N1_LABELS));
        model.addAttribute("formeN2Labels", List.of(FORME_N2_LABELS));
        return view;
    }

    @GetMapping("/geometrie/forme/lecon")
    public String leconForme(@RequestParam(defaultValue = "1") int niveau, Model model, HttpSession session) {
        if (niveau < 1 || niveau > 2) {
            niveau = 2;
        }
        String view = lecon("forme", niveau, model, session);
        model.addAttribute("formeN1Shapes", formesAvecPoints(FORME_N1_KEYS, FORME_N1_LABELS, FORME_N1_POINTS));
        model.addAttribute("formeN2Shapes", formesAvecPoints(FORME_N2_KEYS, FORME_N2_LABELS, FORME_N2_POINTS));
        return view;
    }

    private static List<Map<String, String>> formesAvecPoints(String[] keys, String[] labels, String[] points) {
        List<Map<String, String>> formes = new ArrayList<>();
        for (int i = 0; i < keys.length; i++) {
            formes.add(Map.of(
                    "key", keys[i],
                    "label", labels[i],
                    "points", points[i] == null ? "" : points[i]));
        }
        return formes;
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
            case "Physique" -> "/physique/";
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

    @PostMapping("/algebre/fraction/chrono/{id}")
    public String saveChronoFraction(@PathVariable Long id,
                                     @RequestParam int duree,
                                     @RequestParam(required = false, defaultValue = "1") int niveau,
                                     HttpSession session) {
        return saveChrono("fraction", id, duree, niveau, session);
    }

    private String saveChrono(String operation, Long id, int duree, int niveau, HttpSession session) {
        String login = (String) session.getAttribute("userLogin");
        String back = "redirect:/algebre/" + operation + "?niveau=" + (niveau >= 1 && niveau <= 4 ? niveau : 1);
        if (!"admin".equals(login)) {
            return back;
        }
        Optional<Exercice> target = exerciceRepository.findById(id);
        if (target.isEmpty()) {
            return back;
        }
        Exercice exercice = target.get();
        if (duree < 1 || duree > 120) {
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

    @PostMapping("/algebre/fraction/result")
    public String saveResultFraction(@RequestParam int niveau,
                                     @RequestParam String mode,
                                     @RequestParam int seconde,
                                     @RequestParam int correct,
                                     HttpSession session) {
        return saveResult("Algèbre", "fraction", "algebre", niveau, mode, seconde, correct, session);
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
        // Les formes n'ont que deux niveaux : 1 (simples) et 2 (avancées).
        if (niveau < 1 || niveau > 2) {
            niveau = 2;
        }
        int niveauFinal = niveau;
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        boolean advanced = niveauFinal >= 2;
        String[] shapeKeys = advanced ? FORME_N2_KEYS : FORME_N1_KEYS;
        String[] shapeLabels = advanced ? FORME_N2_LABELS : FORME_N1_LABELS;
        String[] shapePoints = advanced ? FORME_N2_POINTS : FORME_N1_POINTS;
        Set<String> rotatable = advanced ? FORME_N2_ROTATABLE : FORME_N1_ROTATABLE;
        Random random = new Random();
        int count = marathon ? 100 : 10;
        List<Map<String, Object>> questions = new ArrayList<>();
        List<String> recentes = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            questions.add(questionSansRepetition(recentes, () -> {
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
                return question;
            }, q -> (String) q.get("shape")));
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
        int niveauFinal = niveau;
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        Random random = new Random();
        int count = marathon ? 100 : 10;
        int minuteStep = niveauFinal == 2 ? 1 : 5;
        List<Map<String, Object>> questions = new ArrayList<>();
        List<String> recentes = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            questions.add(questionSansRepetition(recentes, () -> {
                int h = 1 + random.nextInt(12);
                int m = minuteStep * random.nextInt(60 / minuteStep);
                if (niveauFinal == 3 || niveauFinal == 4) {
                    return Map.of("h", h, "m", m);
                }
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
                return Map.of("h", h, "m", m, "choices", choices, "answer", answer);
            }, q -> q.get("h") + "x" + q.get("m")));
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
        int niveauFinal = niveau;
        boolean marathon = mode.equals("marathon");
        if (!mode.equals("libre") && !mode.equals("chrono") && !marathon) {
            mode = "libre";
        }
        Random random = new Random();
        int count = marathon ? 100 : 10;
        List<Map<String, Object>> questions = new ArrayList<>();
        List<String> recentes = new ArrayList<>();
        if (operation.equals("multiplication")) {
            boolean custom = customA != null && customB != null;
            for (int i = 0; i < count; i++) {
                questions.add(questionSansRepetition(recentes, () -> {
                    int a = custom ? customA
                            : niveauFinal == 1 ? 2 + random.nextInt(8)
                            : niveauFinal == 2 ? 10 + random.nextInt(90)
                            : 100 + random.nextInt(900);
                    int b = custom ? customB : 2 + random.nextInt(8);
                    List<Map<String, Integer>> parts = new ArrayList<>();
                    int power = 1;
                    int tmp = a;
                    while (tmp > 0) {
                        int digit = tmp % 10;
                        int placeValue = digit * power;
                        if (niveauFinal > 1) {
                            parts.add(Map.of("v", placeValue, "p", placeValue * b));
                        }
                        power *= 10;
                        tmp /= 10;
                    }
                    return Map.of("a", a, "b", b, "parts", parts, "answer", a * b);
                }, q -> Math.min((Integer) q.get("a"), (Integer) q.get("b"))
                        + "x" + Math.max((Integer) q.get("a"), (Integer) q.get("b"))));
            }
        } else if (operation.equals("division")) {
            boolean custom = customA != null && customB != null;
            for (int i = 0; i < count; i++) {
                questions.add(questionSansRepetition(recentes, () -> {
                    int a;
                    int b;
                    if (custom) {
                        a = customA;
                        b = customB;
                    } else if (niveauFinal == 1) {
                        // Table de multiplication à l'envers : division exacte.
                        b = 2 + random.nextInt(8);
                        a = b * (2 + random.nextInt(8));
                    } else {
                        b = 2 + random.nextInt(8);
                        int min = niveauFinal == 2 ? 10 : 100;
                        int max = niveauFinal == 2 ? 100 : 1000;
                        // Le quotient doit être au moins b pour éviter les divisions triviales.
                        a = Math.max(min, b * b) + random.nextInt(max - Math.max(min, b * b));
                    }
                    int q = a / b;
                    int r = a % b;
                    // Au niveau 1 (hors debug), division exacte d'une table : pas d'étapes intermédiaires.
                    List<Map<String, Object>> parts = custom || niveauFinal > 1 ? divisionSteps(a, b) : List.of();
                    return Map.of("a", a, "b", b, "q", q, "r", r, "n", String.valueOf(a).length(), "parts", parts);
                }, q -> q.get("a") + "x" + q.get("b")));
            }
        } else {
            int max = (int) Math.pow(10, niveauFinal);
            int min = (niveauFinal == 1) ? 0 : (int) Math.pow(10, niveauFinal - 1);
            for (int i = 0; i < count; i++) {
                questions.add(questionSansRepetition(recentes, () -> {
                    int a = min + random.nextInt(max - min);
                    int b = min + random.nextInt(max - min);
                    if (sign.equals("-") && b > a) {
                        int tmp = a;
                        a = b;
                        b = tmp;
                    }
                    int answer = sign.equals("-") ? a - b : a + b;
                    return Map.of("a", a, "b", b, "answer", answer);
                }, q -> sign.equals("+")
                        ? Math.min((Integer) q.get("a"), (Integer) q.get("b"))
                        + "x" + Math.max((Integer) q.get("a"), (Integer) q.get("b"))
                        : q.get("a") + "x" + q.get("b")));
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

    /**
     * Étapes de la division posée « à la française », dans l'ordre où l'élève les écrit :
     * pour chaque chiffre du quotient, le produit à soustraire ("p"), puis soit le nouveau
     * dividende partiel avec le chiffre abaissé ("d"), soit, à la dernière étape, le reste ("r").
     * "o" est le nombre de colonnes entre la fin du nombre et la fin du dividende (pour l'alignement).
     */
    private List<Map<String, Object>> divisionSteps(int a, int b) {
        String digits = String.valueOf(a);
        int n = digits.length();
        int end = 0;
        while (end < n - 1 && Integer.parseInt(digits.substring(0, end + 1)) < b) {
            end++;
        }
        int partial = Integer.parseInt(digits.substring(0, end + 1));
        List<Map<String, Object>> steps = new ArrayList<>();
        while (true) {
            int product = (partial / b) * b;
            int rest = partial - product;
            steps.add(Map.of("k", "p", "v", product, "e", end, "o", n - 1 - end));
            if (end == n - 1) {
                steps.add(Map.of("k", "r", "v", rest, "e", end, "o", 0));
                return steps;
            }
            end++;
            partial = rest * 10 + (digits.charAt(end) - '0');
            steps.add(Map.of("k", "d", "v", partial, "e", end, "o", n - 1 - end));
        }
    }

    @GetMapping("/algebre/multiplication/lecon")
    public String leconMultiplication(@RequestParam(defaultValue = "1") int niveau, Model model, HttpSession session) {
        return lecon("multiplication", niveau, model, session);
    }

    @GetMapping("/algebre/division/lecon")
    public String leconDivision(@RequestParam(defaultValue = "1") int niveau, Model model, HttpSession session) {
        return lecon("division", niveau, model, session);
    }

    private String lecon(String operation, int niveau, Model model, HttpSession session) {
        model.addAttribute("niveau", niveau >= 1 && niveau <= 4 ? niveau : 1);
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        return "lecon-" + operation;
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

// Centrale nucléaire animée (page /physique/nucleaire).
// Les barres de contrôle règlent la puissance du réacteur ; la chaleur fait de la vapeur dans le
// générateur de vapeur, la vapeur fait tourner la turbine, qui entraîne l'alternateur, qui envoie
// l'électricité sur la ligne THT.
// Deux onglets (data-onglet du SVG) : « apprendre » (pas de score, pas de fin) et « jeu1 » (on part avec
// POINTS_DEPART points, éliminé à 0, la partie dure JOURS jours).
// Un calcul par seconde réelle ; chaque calcul avance le jeu de 1 s, 1 min ou 10 min selon la vitesse
// (touches + / −, Espace = pause). Météo, demande et score restent par tranches de 10 minutes de jeu.
// Le régulateur publie chaque jour à 8h un bulletin (prévision météo et besoin entre 50 et 100 %,
// connu 24 h à l'avance). À chaque tranche, la météo réelle (nuages, vent, température) s'écarte de la
// prévision et la demande avec, d'au plus ±5 %. Score par tranche : à 5 % près +1, au-delà de 15 % −1.
// Modèle pédagogique :
// combustible neuf (75 % de barres remontées = 100 % = 1 000 MW), montée en puissance limitée,
// xénon 135, pression du pressuriseur avec soupape et arrêt automatique. Pas une simulation réelle.
(function () {
    const NS = 'http://www.w3.org/2000/svg';
    const svg = document.getElementById('centrale');
    if (!svg) return;

    function el(nom, attrs, parent) {
        const e = document.createElementNS(NS, nom);
        for (const k in attrs) e.setAttribute(k, attrs[k]);
        if (parent) parent.appendChild(e);
        return e;
    }

    // ---------- Ligne THT : pylônes de plus en plus petits vers l'horizon ----------
    const tht = document.getElementById('tht');
    const pylones = [  // centre x, pied y, hauteur
        [150, 480, 250], [92, 395, 130], [58, 352, 70], [36, 334, 38], [22, 325, 20]
    ];
    const attaches = [];  // pour chaque pylône : 4 points d'accroche des câbles
    pylones.slice().reverse().forEach(([cx, by, h], iInv) => {
        const loin = pylones.length - 1 - iInv;  // 0 = le plus proche
        const g = el('g', {stroke: '#4a4f54', fill: 'none', 'stroke-width': Math.max(.5, h / 110),
            opacity: 1 - loin * .12}, tht);
        const bas = .17 * h, haut = .035 * h, yh = by - .86 * h;
        el('polyline', {points: [cx - bas, by, cx - haut, yh, cx, by - h, cx + haut, yh, cx + bas, by].join(' ')}, g);
        const n = 6;  // croisillons
        let pts = [];
        for (let i = 0; i <= n; i++) {
            const t = i / n, y = by - t * (by - yh), demi = bas + t * (haut - bas);
            pts.push(i % 2 ? cx + demi : cx - demi, y);
        }
        el('polyline', {points: pts.join(' ')}, g);
        const w = .5 * h, ya = by - .8 * h, yb = by - .64 * h;
        el('line', {x1: cx - w / 2, y1: ya, x2: cx + w / 2, y2: ya}, g);
        el('line', {x1: cx - .38 * w, y1: yb, x2: cx + .38 * w, y2: yb}, g);
        attaches[loin] = [[cx + w / 2, ya], [cx - w / 2, ya], [cx + .38 * w, yb], [cx - .38 * w, yb]];
    });
    const bornes = [[258, 248], [282, 248], [318, 248], [342, 248]];  // sur l'alternateur
    const cablesFlux = [];
    for (let c = 0; c < 4; c++) {
        let pts = [bornes[c]].concat(attaches.map(a => a[c]));
        let d = 'M' + pts[0][0] + ' ' + pts[0][1];
        for (let i = 1; i < pts.length; i++) {
            const [x0, y0] = pts[i - 1], [x1, y1] = pts[i];
            const fleche = Math.hypot(x1 - x0, y1 - y0) * .07;
            d += ' Q' + (x0 + x1) / 2 + ' ' + ((y0 + y1) / 2 + fleche) + ' ' + x1 + ' ' + y1;
        }
        el('path', {d, stroke: '#333', 'stroke-width': 1.2, fill: 'none'}, tht);
        cablesFlux.push(el('path', {d, stroke: '#ffd400', 'stroke-width': 2.4, fill: 'none',
            'stroke-dasharray': '4 16', opacity: 0, 'stroke-linecap': 'round'}, tht));
    }

    // ---------- Tuyaux (dessinés dans le sens de circulation) ----------
    const tuyaux = document.getElementById('tuyaux');
    const COUL = {
        vapeur: ['#dbe8f4', '#8aa2b8'],
        secondaire: ['#2d6fd1', '#1b3f78'],
        riviere: ['#1f5fa8', '#123a68'],
        primaire: ['#2fb8ec', '#0f5f86']
    };
    const flux = [];      // {path, type, longueur}
    const lueurs = [];    // halos du circuit primaire
    function tuyau(type, d, largeur, fleches) {
        const g = el('g', {fill: 'none'}, tuyaux);
        if (type === 'primaire') {
            lueurs.push(el('path', {d, stroke: '#8fe9ff', 'stroke-width': largeur + 8, filter: 'url(#flouLeger)', opacity: 0}, g));
        }
        el('path', {d, stroke: COUL[type][1], 'stroke-width': largeur + 3}, g);
        const p = el('path', {d, stroke: COUL[type][0], 'stroke-width': largeur}, g);
        const f = el('path', {d, stroke: '#fff', 'stroke-width': Math.max(1.5, largeur * .35),
            'stroke-dasharray': '5 13', 'stroke-linecap': 'round', opacity: .65}, g);
        flux.push({path: f, type});
        const L = p.getTotalLength();
        (fleches || []).forEach(t => {
            const a = p.getPointAtLength(L * t - 1), b = p.getPointAtLength(L * t + 1);
            const ang = Math.atan2(b.y - a.y, b.x - a.x) * 180 / Math.PI;
            el('polygon', {points: '-6,-7 8,0 -6,7', fill: '#fff', stroke: COUL[type][1], 'stroke-width': 1.5,
                transform: 'translate(' + a.x + ' ' + a.y + ') rotate(' + ang + ')'}, g);
        });
    }
    tuyau('vapeur', 'M800 140 V110 H560 V265', 10, [.45]);
    tuyau('vapeur', 'M500 352 V380', 10);
    tuyau('secondaire', 'M560 450 V470 H790 V420', 8, [.25, .8]);
    // Eau de la rivière : entre en bas à gauche du condenseur, fait un aller-retour dans les tubes,
    // ressort en haut à gauche et retourne à la rivière (sans se mélanger à l'eau du circuit secondaire).
    tuyau('riviere', 'M385 545 V430 H420', 8, [.3]);
    ['M420 430 H600', 'M600 414 H420', 'M600 398 H420'].forEach(d => tuyau('riviere', d, 5));
    tuyau('riviere', 'M420 398 H350 V545', 8, [.7]);
    tuyau('primaire', 'M990 290 H900 V370 H840', 8, [.3]);
    tuyau('primaire', 'M840 370 H818 V200 A18 18 0 0 0 782 200 V395 H840', 6);
    tuyau('primaire', 'M840 395 H870 V445 H975 V410 H990', 8, [.75]);

    // ---------- Pompes ----------
    const pompes = [];
    function pompe(cx, cy, type, nom, texteX, texteY, ancre) {
        const g = el('g', {}, tuyaux);
        el('circle', {cx, cy, r: 14, fill: '#eceff1', stroke: '#37474f', 'stroke-width': 2}, g);
        const roue = el('g', {stroke: '#37474f', 'stroke-width': 2.5, 'stroke-linecap': 'round'}, g);
        for (let i = 0; i < 3; i++) {
            const a = i * 2 * Math.PI / 3;
            el('line', {x1: cx, y1: cy, x2: cx + 9 * Math.cos(a), y2: cy + 9 * Math.sin(a)}, roue);
        }
        el('circle', {cx, cy, r: 2.5, fill: '#37474f'}, g);
        const t = el('text', {x: cx + texteX, y: cy + texteY, 'text-anchor': ancre, class: 'etiq petite'}, g);
        t.textContent = nom;
        pompes.push({roue, cx, cy, type, angle: 0});
    }
    pompe(385, 490, 'riviere', 'Pompe condenseur', -45, 4, 'end');
    pompe(690, 470, 'secondaire', 'Pompe circuit secondaire', 0, 28, 'middle');
    pompe(930, 445, 'primaire', 'Pompe circuit primaire', 0, 28, 'middle');

    // Bulles de vapeur dans le générateur de vapeur
    const bullesG = document.getElementById('bulles');
    const bulles = [];
    for (let i = 0; i < 14; i++) {
        bulles.push({c: el('circle', {r: 2 + Math.random() * 2.5, fill: '#fff', opacity: 0}, bullesG),
            x: 766 + Math.random() * 68, y: 300 + Math.random() * 115});
    }

    // ---------- Réacteur : combustible et barres de contrôle ----------
    // Le combustible occupe y = 330 à 425. Le bas des barres va de 330 (0 % : juste au-dessus
    // des crayons, comme une barre « extraite » dans la réalité) à 425 (100 % : tout le cœur couvert).
    const combustible = [];
    for (let i = 0; i < 6; i++) {
        combustible.push(el('rect', {x: 1006 + 16 * i, y: 330, width: 10, height: 95, rx: 2,
            fill: '#b08a2e', stroke: '#6b5419', 'stroke-width': 1}, document.getElementById('combustible')));
    }
    const barres = document.getElementById('barres');
    el('rect', {x: 1047, y: 0, width: 6, height: 210, fill: '#78828a'}, barres);
    el('rect', {x: 1012, y: 205, width: 76, height: 6, rx: 2, fill: '#3b4146'}, barres);
    for (let i = 0; i < 5; i++) {
        el('rect', {x: 1017 + 16 * i, y: 210, width: 4, height: 110, fill: '#2b2f33'}, barres);
    }

    // ---------- Constantes du jeu (ordres de grandeur d'un REP français, simplifiés) ----------
    const TOURS_PAR_HEURE = 6, TOURS_PAR_JOUR = 144;   // 1 tranche = 10 minutes de jeu
    const JEU = svg.dataset.onglet === 'jeu1';           // false = onglet « Apprendre » : sans conséquence
    const JOURS = 15;                                    // durée d'une partie (onglet jeu)
    const POINTS_DEPART = 50;                            // onglet jeu : éliminé quand on retombe à 0
    // Minutes de jeu par seconde réelle (un calcul par seconde) : de 1 à 60 min, minute par minute
    const VITESSES = Array.from({length: 60}, (_, i) => ({min: i + 1, nom: '1 s = ' + (i + 1) + ' min'}));
    const ZONE_VERTE = 5, ZONE_ROUGE = 15;               // écart production / demande (en % de 1 000 MW)
    const ALEA_MAX = 5;                                  // la demande reste à ±5 % de la prévision
    const VUE_PASSE = 36, VUE_AVENIR = 144;              // courbe : 6 h passées, 24 h de prévision
    const W_100 = .75;       // combustible neuf : barres remontées à 75 % -> 100 % (1 000 MW)
    const K_XE = 10;         // poids du xénon à l'équilibre à 100 % (en % de puissance perdue)
    const LI = Math.LN2 / 6.57, LX = Math.LN2 / 9.14;   // décroissance iode 135 / xénon 135 (par heure)
    const B_XE = .25, C_XE = LX + B_XE;                  // combustion du xénon par les neutrons
    const MONTEE_DEMARRAGE = 1.5, MONTEE = 3, DESCENTE = 4;  // % de Pn par tranche de 10 min
    const P_NOM = 155, P_ASPERSION = 158, P_SOUPAPE = 162, P_FERMETURE = 158, P_AAR = 166;
    const T_FROIDE = 286;    // °C, branche froide (entrée cuve)
    const JOURS_SEMAINE = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
    // Consommation typique d'une journée d'hiver en France (0 = creux de la nuit, 1 = pointe du soir), heure 0 à 23
    const CONSO = [.45, .35, .28, .22, .20, .25, .45, .70, .85, .90, .90, .90,
                   .86, .80, .75, .72, .74, .85, .97, 1, .93, .82, .70, .62];
    const RAMPE_DEMARRAGE = [0, 5, 10, 16, 22, 36, 50, 64, 78, 92];  // jour 0, à partir de 8h

    // ---------- Sons (synthétisés, aucun fichier) ----------
    const Son = (function () {
        let ctx = null, bruit = null;
        function init() {
            const AC = window.AudioContext || window.webkitAudioContext;
            if (!AC) return;
            if (!ctx) {
                ctx = new AC();
                bruit = ctx.createBuffer(1, ctx.sampleRate * 2, ctx.sampleRate);
                const d = bruit.getChannelData(0);
                for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
            }
            if (ctx.state === 'suspended') ctx.resume();
        }
        function enveloppe(g, t0, monte, tenue, descend, vol) {
            g.gain.setValueAtTime(.0001, t0);
            g.gain.exponentialRampToValueAtTime(vol, t0 + monte);
            g.gain.setValueAtTime(vol, t0 + monte + tenue);
            g.gain.exponentialRampToValueAtTime(.0001, t0 + monte + tenue + descend);
        }
        function source() {
            const s = ctx.createBufferSource();
            s.buffer = bruit;
            s.loop = true;
            s.loopStart = Math.random();
            return s;
        }
        // Jet de vapeur de la soupape : « pschhhh » aigu et puissant
        function souffle(duree, vol) {
            const t0 = ctx.currentTime, s = source();
            const hp = ctx.createBiquadFilter(); hp.type = 'highpass'; hp.frequency.value = 900;
            const pk = ctx.createBiquadFilter(); pk.type = 'peaking'; pk.frequency.value = 3200; pk.Q.value = 1.5; pk.gain.value = 10;
            const g = ctx.createGain();
            enveloppe(g, t0, .04, duree - .3, .26, vol);
            s.connect(hp).connect(pk).connect(g).connect(ctx.destination);
            s.start(t0, Math.random()); s.stop(t0 + duree + .05);
            const o = ctx.createOscillator(), go = ctx.createGain();  // léger sifflement
            o.frequency.value = 2300 + Math.random() * 200;
            enveloppe(go, t0, .05, duree - .3, .25, vol * .07);
            o.connect(go).connect(ctx.destination);
            o.start(t0); o.stop(t0 + duree + .05);
        }
        // Claquement métallique de la soupape qui se soulève
        function clac() {
            const t0 = ctx.currentTime;
            const o = ctx.createOscillator(), g = ctx.createGain(), lp = ctx.createBiquadFilter();
            o.type = 'square';
            o.frequency.setValueAtTime(140, t0);
            o.frequency.exponentialRampToValueAtTime(45, t0 + .18);
            lp.type = 'lowpass'; lp.frequency.value = 700;
            enveloppe(g, t0, .005, .02, .2, .5);
            o.connect(lp).connect(g).connect(ctx.destination);
            o.start(t0); o.stop(t0 + .3);
        }
        // Grincement de dilatation du métal qui chauffe : gémissement grave + petits « tac »
        function dilatation(force) {
            const t0 = ctx.currentTime, duree = .5 + Math.random() * .5;
            const f0 = 55 + Math.random() * 45;
            const o = ctx.createOscillator(), g = ctx.createGain(), lp = ctx.createBiquadFilter();
            const lfo = ctx.createOscillator(), glfo = ctx.createGain();
            o.type = 'sawtooth';
            o.frequency.setValueAtTime(f0, t0);
            o.frequency.linearRampToValueAtTime(f0 * (1.2 + Math.random() * .4), t0 + duree);
            lfo.frequency.value = 14 + Math.random() * 10; glfo.gain.value = f0 * .08;
            lfo.connect(glfo).connect(o.frequency);
            lp.type = 'lowpass'; lp.frequency.value = 500 + Math.random() * 400; lp.Q.value = 9;
            enveloppe(g, t0, .08, duree - .2, .15, .05 + .08 * force);
            o.connect(lp).connect(g).connect(ctx.destination);
            o.start(t0); lfo.start(t0); o.stop(t0 + duree + .05); lfo.stop(t0 + duree + .05);
            const n = 2 + Math.floor(Math.random() * 3);
            let t = t0 + Math.random() * .2;
            for (let i = 0; i < n; i++) {
                const s = source(), bp = ctx.createBiquadFilter(), gt = ctx.createGain();
                bp.type = 'bandpass'; bp.frequency.value = 700 + Math.random() * 1800; bp.Q.value = 18;
                enveloppe(gt, t, .002, .01, .05, .5 + .5 * force);
                s.connect(bp).connect(gt).connect(ctx.destination);
                s.start(t, Math.random()); s.stop(t + .08);
                t += .08 + Math.random() * .25;
            }
        }
        // Alarme d'arrêt automatique
        function alarme() {
            const t0 = ctx.currentTime;
            for (let i = 0; i < 6; i++) {
                const o = ctx.createOscillator(), g = ctx.createGain();
                o.type = 'square'; o.frequency.value = i % 2 ? 660 : 880;
                enveloppe(g, t0 + i * .25, .01, .18, .04, .06);
                o.connect(g).connect(ctx.destination);
                o.start(t0 + i * .25); o.stop(t0 + i * .25 + .25);
            }
        }
        const sur = f => function () { if (ctx) f.apply(null, arguments); };
        return {init, souffle: sur(souffle), clac: sur(clac), dilatation: sur(dilatation), alarme: sur(alarme)};
    })();

    // ---------- Outils ----------
    const txt = id => document.getElementById(id);
    const borne = (x, a, b) => Math.min(b, Math.max(a, x));
    const lerp = (a, b, f) => a + (b - a) * f;
    const hasard = tab => tab[Math.floor(Math.random() * tab.length)];
    const gauss = () => Math.sqrt(-2 * Math.log(1 - Math.random())) * Math.cos(2 * Math.PI * Math.random());
    const deux = n => (n < 10 ? '0' : '') + n;
    const virgule = (x, d) => x.toFixed(d).replace('.', ',');
    const signe = x => (x >= 0 ? '+' : '−') + virgule(Math.abs(x), 1);
    const mw = pct => Math.round(pct * 10).toLocaleString('fr-FR');
    const heureDecimale = tt => (8 + tt / TOURS_PAR_HEURE) % 24;
    function horloge(tt, secondes) {   // tt en tranches (peut être fractionnaire)
        const s = Math.round((8 * 60 + tt * 10) * 60), m = Math.floor(s / 60);
        return Math.floor(m / 1440) + 'j ' + deux(Math.floor(m % 1440 / 60)) + 'h' + deux(m % 60)
            + (secondes ? ':' + deux(s % 60) : '');
    }

    // ---------- Météo et demande du réseau ----------
    // Besoin en électricité nucléaire (% de 1 000 MW) = consommation − solaire − éolien + chauffage.
    const ensoleillement = hf => hf > 8 && hf < 17 ? Math.sin(Math.PI * (hf - 8) / 9) : 0;
    const clarte = hf => borne(Math.sin(Math.PI * (hf - 7.3) / 10.4) * 3, 0, 1);  // jour / nuit pour le ciel
    function consoH(hf) {
        const h0 = Math.floor(hf) % 24;
        return lerp(CONSO[h0], CONSO[(h0 + 1) % 24], hf - Math.floor(hf));
    }
    const effetSolaire = (nuages, hf) => 16 * (1 - nuages) * ensoleillement(hf);
    const effetEolien = v => v >= 90 ? 0 : 14 * borne((v - 10) / 50, 0, 1);   // tempête : éoliennes arrêtées
    const effetChauffage = temp => temp < 8 ? 8 - temp : 0;
    function effetWeekend(d) {
        const n = JOURS_SEMAINE[d % 7];
        return n === 'samedi' ? 4 : n === 'dimanche' ? 7 : 0;
    }
    const besoin = (hf, d, m) => 55 + 45 * consoH(hf) + effetChauffage(m.temp) - effetSolaire(m.nuages, hf) - effetEolien(m.vent) - effetWeekend(d);
    const cielTexte = (n, nuit) => n < .25 ? (nuit ? 'dégagé' : 'ensoleillé') : n < .55 ? 'éclaircies' : n < .8 ? 'nuageux' : 'couvert';
    const ventTexte = v => v < 10 ? 'calme' : v < 25 ? 'faible' : v < 40 ? 'modéré' : v < 60 ? 'fort' : v < 90 ? 'très fort' : 'tempête';

    // Prévision d'une journée de jeu (8h -> 8h) : météo heure par heure et besoin prévu, entre 50 et 100 %.
    const jours = [];
    function genererJour(d) {
        const veille = d > 0 ? jours[d - 1].meteo[23] : {nuages: Math.random(), vent: 10 + Math.random() * 30, temp: 3};
        const nuagesBase = borne(hasard([.1, .4, .65, .9]) + (Math.random() - .5) * .1, 0, 1);
        const ventBase = 3 + Math.pow(Math.random(), 1.3) * 70;
        const tempMoy = -3 + Math.random() * 13;
        const phase = Math.random() * 6.3;
        const jour = {d, nom: JOURS_SEMAINE[d % 7], meteo: [], prev: []};
        for (let k = 0; k < 24; k++) {
            const h = (8 + k) % 24, a = Math.min(1, k / 6);   // transition douce depuis la veille
            const m = {
                nuages: borne(lerp(veille.nuages, nuagesBase, a) + .15 * Math.sin(phase + k / 3.5), 0, 1),
                vent: Math.max(0, lerp(veille.vent, ventBase, a) + 6 * Math.sin(Math.PI * (h - 8) / 12)),
                temp: lerp(veille.temp, tempMoy + 4 * Math.sin(2 * Math.PI * (h - 9) / 24), a)
            };
            jour.meteo.push(m);
            let p = borne(besoin(h, d, m), 50, 100);
            if (d === 0 && k < RAMPE_DEMARRAGE.length) p = Math.min(p, RAMPE_DEMARRAGE[k]);
            jour.prev.push(p);
        }
        return jour;
    }
    function jour(d) {
        while (jours.length <= d) jours.push(genererJour(jours.length));
        return jours[d];
    }
    // Valeur prévue à la tranche tt (interpolée entre deux heures)
    function interpole(tt, lire) {
        const d = Math.floor(tt / TOURS_PAR_JOUR), r = tt % TOURS_PAR_JOUR;
        const k = Math.floor(r / TOURS_PAR_HEURE), f = (r % TOURS_PAR_HEURE) / TOURS_PAR_HEURE;
        const a = lire(jour(d), k), b = k < 23 ? lire(jour(d), k + 1) : lire(jour(d + 1), 0);
        return lerp(a, b, f);
    }
    const prevision = tt => interpole(tt, (j, k) => j.prev[k]);
    const meteoPrevue = tt => ({
        nuages: interpole(tt, (j, k) => j.meteo[k].nuages),
        vent: interpole(tt, (j, k) => j.meteo[k].vent),
        temp: interpole(tt, (j, k) => j.meteo[k].temp)
    });

    // Aléas : la météo réelle s'écarte doucement de la prévision (marche aléatoire qui revient vers 0).
    const alea = {nuages: 0, vent: 0, temp: 0, conso: 0};
    function avancerAlea() {
        alea.nuages = borne(.93 * alea.nuages + .05 * gauss(), -.5, .5);
        alea.vent = borne(.93 * alea.vent + 2.2 * gauss(), -25, 25);
        alea.temp = borne(.97 * alea.temp + .2 * gauss(), -4, 4);
        alea.conso = borne(.9 * alea.conso + .25 * gauss(), -1.5, 1.5);
    }
    function calculerDemande(tt) {
        const hf = heureDecimale(tt), mp = meteoPrevue(tt);
        const mr = {nuages: borne(mp.nuages + alea.nuages, 0, 1), vent: Math.max(0, mp.vent + alea.vent), temp: mp.temp + alea.temp};
        const effets = {
            solaire: effetSolaire(mp.nuages, hf) - effetSolaire(mr.nuages, hf),
            eolien: effetEolien(mp.vent) - effetEolien(mr.vent),
            chauffage: effetChauffage(mr.temp) - effetChauffage(mp.temp),
            conso: alea.conso
        };
        const brut = effets.solaire + effets.eolien + effets.chauffage + effets.conso;
        const ecart = borne(brut, -ALEA_MAX, ALEA_MAX);
        const prev = prevision(tt);
        return {prev, ecart, brut, effets, meteo: mr, meteoPrev: mp, demande: borne(prev + ecart, 0, 100)};
    }

    function texteBulletin(d) {
        const j = jour(d), dem = jour(d + 1);
        const moy = (tab, f) => tab.reduce((s, m) => s + f(m), 0) / tab.length;
        const resume = jj => {
            const vents = jj.meteo.map(m => m.vent), temps = jj.meteo.map(m => m.temp);
            return {ciel: cielTexte(moy(jj.meteo, m => m.nuages)), vMin: Math.min.apply(null, vents), vMax: Math.max.apply(null, vents),
                tMin: Math.min.apply(null, temps), tMax: Math.max.apply(null, temps), pMin: Math.min.apply(null, jj.prev), pMax: Math.max.apply(null, jj.prev)};
        };
        const a = resume(j), b = resume(dem);
        const icone = {ensoleillé: 'bi-sun', éclaircies: 'bi-cloud-sun', nuageux: 'bi-cloud', couvert: 'bi-clouds'}[a.ciel];
        let html = '<h2 class="h4"><i class="bi bi-broadcast-pin text-primary me-2"></i>Bulletin du régulateur — jour ' + d + ' (' + j.nom + ')</h2>';
        if (d === 0) {
            html += '<p class="mb-2"><strong>Démarrage du réacteur.</strong> Le combustible est presque neuf, les barres de contrôle sont au fond : le réacteur est à l’arrêt, chaud (286 °C, 155 bar). '
                + 'Remonte les barres doucement : à <strong>75 %</strong> on atteint <strong>100 %</strong> soit <strong>1 000 MW</strong>. '
                + 'La puissance monte lentement (1,5 % par tranche de 10 min sous 25 %, puis 3 %) : anticipe en regardant la prévision !</p>'
                + (JEU ? '<p class="mb-2"><strong>Règles :</strong> toutes les 10 minutes de jeu, on compare ta production à la demande : '
                    + '<span class="badge bg-success">à ' + ZONE_VERTE + ' % près : +1 point</span> '
                    + '<span class="badge bg-secondary">entre ' + ZONE_VERTE + ' et ' + ZONE_ROUGE + ' % : 0</span> '
                    + '<span class="badge bg-danger">plus de ' + ZONE_ROUGE + ' % : −1 point</span>. '
                    + 'Tu pars avec <strong>' + POINTS_DEPART + ' points</strong> : à 0 point, tu es <strong>éliminé</strong>. La partie dure ' + JOURS + ' jours. '
                    : '<p class="mb-2"><strong>Mode apprendre :</strong> pas de points ni d’élimination, essaie librement de suivre la demande. ')
                + 'La demande suit la prévision à ±' + ALEA_MAX + ' % selon la vraie météo (nuages, vent, froid). '
                + 'Au-delà de 100 %, la pression monte : soupape à ' + P_SOUPAPE + ' bar, arrêt automatique à ' + P_AAR + ' bar.</p>'
                + '<p class="mb-2 small"><kbd>Espace</kbd> : pause. <kbd>+</kbd> / <kbd>−</kbd> : vitesse du temps (1 s réelle = 10 min, 1 min ou 1 s de jeu).</p>';
        }
        const effets = [];
        if (a.ciel === 'ensoleillé' || a.ciel === 'éclaircies') effets.push('<i class="bi bi-sun text-warning"></i> Soleil (' + a.ciel + ') : vers midi les panneaux solaires produisent, on te demandera <strong>moins</strong>.');
        else effets.push('<i class="bi bi-clouds"></i> Ciel ' + a.ciel + ' : peu de solaire, on compte <strong>plus</strong> sur toi.');
        effets.push('<i class="bi bi-wind text-primary"></i> Vent ' + Math.round(a.vMin) + ' à ' + Math.round(a.vMax) + ' km/h : '
            + (a.vMax >= 90 ? 'tempête possible, les éoliennes s’arrêtent par sécurité au-dessus de 90 km/h !'
                : a.vMax > 40 ? 'les éoliennes produisent beaucoup, demande <strong>plus basse</strong>.'
                : a.vMax > 15 ? 'les éoliennes aident un peu.' : 'presque pas d’éolien.'));
        effets.push('<i class="bi bi-thermometer-half text-info"></i> ' + Math.round(a.tMin) + ' à ' + Math.round(a.tMax) + ' °C'
            + (a.tMin < 8 ? ' : il fait froid, les chauffages consomment, demande <strong>plus haute</strong>.' : '.'));
        effets.push('<i class="bi bi-moon-stars"></i> La nuit on consomme peu ; <i class="bi bi-lightbulb text-warning"></i> pointe le soir (18h–20h).');
        if (effetWeekend(d)) effets.push('<i class="bi bi-calendar-heart"></i> Week-end : les usines et bureaux consomment moins.');
        html += '<div class="d-flex align-items-center gap-3 mb-2"><i class="bi ' + icone + ' fs-1 text-warning"></i>'
            + '<ul class="list-unstyled small mb-0">' + effets.map(e => '<li>' + e + '</li>').join('') + '</ul></div>'
            + '<p class="small mb-1">Aujourd’hui : de <strong>' + mw(a.pMin) + '</strong> à <strong>' + mw(a.pMax) + ' MW</strong>. '
            + 'Demain (' + dem.nom + ') : ciel ' + b.ciel + ', vent ' + Math.round(b.vMin) + '–' + Math.round(b.vMax) + ' km/h, '
            + Math.round(b.tMin) + ' à ' + Math.round(b.tMax) + ' °C, de ' + mw(b.pMin) + ' à ' + mw(b.pMax) + ' MW.</p>';
        return html;
    }

    // ---------- État du jeu ----------
    let t = 0;               // nombre de tranches de 10 min depuis le jour 0 à 8h00
    let w = 0;               // barres remontées (0 = au fond, 1 = complètement sorties)
    let P = 0;               // puissance du réacteur, % de la puissance nominale (100 % = 1 000 MW électriques)
    let iode = 0, xenon = 0; // normalisés : 1 = équilibre à 100 % (combustible neuf : pas de xénon au départ)
    let pression = P_NOM, vanne = false, chute = false;
    let points = POINTS_DEPART, dernierResultat = null;
    let minutes = 0;         // minutes de jeu écoulées dans la tranche t (0 à 10)
    let iVitesse = 0;   // le jeu démarre à 1 s = 1 min (on ne peut pas aller plus lentement)
    let enPause = true, fini = false, bulletinOuvert = false;
    let nbSoupape = 0, nbAar = 0, derniereSoupape = -99, tempete = false;
    const compte = {vert: 0, neutre: 0, rouge: 0};
    const dem = [], prod = [], res = [];   // par tranche : demande, production, résultat (+1 / 0 / −1)
    let courant = calculerDemande(0);
    dem[0] = courant.demande;
    let choisi = false;
    const reacteur = document.getElementById('reacteur');

    const puissanceEquilibre = () => Math.max(0, 100 * w / W_100 - K_XE * xenon);
    function temperatures() {
        const exces = Math.max(0, P - 100), surp = Math.max(0, pression - P_NOM);
        const froide = T_FROIDE + .15 * exces + .3 * surp;
        const chaude = T_FROIDE + .37 * Math.min(P, 100) + .8 * exces + .5 * surp;
        const ebullition = 344.8 + .5 * (pression - P_NOM);   // température d'ébullition de l'eau à cette pression
        return {froide, chaude, ebullition};
    }

    function journal(html, classe) {
        const li = document.createElement('li');
        li.className = 'list-group-item py-1 px-2 small' + (classe ? ' ' + classe : '');
        li.innerHTML = '<span class="font-monospace text-muted me-1">' + horloge(t) + '</span>' + html;
        const ul = txt('journal');
        ul.prepend(li);
        while (ul.children.length > 80) ul.lastChild.remove();
    }

    function choisir(oui) {
        choisi = oui;
        reacteur.classList.toggle('choisi', oui);
    }
    function bouger(delta) {
        w = borne(Math.round((w - delta) * 1000) / 1000, 0, 1);  // delta > 0 = descendre
        afficher();
    }
    reacteur.addEventListener('click', e => { e.stopPropagation(); choisir(!choisi); });
    svg.addEventListener('click', () => choisir(false));
    document.addEventListener('keydown', e => {
        if (bulletinOuvert && e.key === 'Enter') { e.preventDefault(); fermerBulletin(); return; }
        if (e.key === 'Escape') { choisir(false); return; }
        if (e.key === ' ' || e.code === 'Space') {
            e.preventDefault();   // pas de défilement ni de clic sur le bouton qui a le focus
            if (document.activeElement && document.activeElement !== document.body) document.activeElement.blur();
            basculerPause();
            return;
        }
        if (e.key === '+' || e.key === '=' || e.code === 'NumpadAdd') { e.preventDefault(); changerVitesse(1); return; }
        if (e.key === '-' || e.code === 'NumpadSubtract') { e.preventDefault(); changerVitesse(-1); return; }
        if (!choisi) return;
        const pas = e.shiftKey ? .02 : .005;
        if (e.key === 'ArrowUp') { bouger(-pas); e.preventDefault(); }
        if (e.key === 'ArrowDown') { bouger(pas); e.preventDefault(); }
    });
    // Boutons : un clic = un cran (0,5 %), appui long = mouvement continu
    [['btnMonter', -.005], ['btnDescendre', .005]].forEach(([id, delta]) => {
        const b = document.getElementById(id);
        let minuterie = null;
        const stop = () => { clearInterval(minuterie); minuterie = null; };
        b.addEventListener('pointerdown', () => {
            bouger(delta);
            stop();
            minuterie = setInterval(() => bouger(delta), 110);
        });
        ['pointerup', 'pointerleave', 'pointercancel'].forEach(ev => b.addEventListener(ev, stop));
    });

    // ---------- Un calcul (une seconde réelle) : avance de VITESSES[iVitesse].min minutes de jeu ----------
    function tour() {
        let reste = VITESSES[iVitesse].min;
        while (reste > 1e-9 && !enPause && !fini) {
            const dm = Math.min(reste, 10 - minutes);
            physique(dm);
            minutes += dm;
            reste -= dm;
            if (minutes >= 10 - 1e-9) { minutes = 0; finTranche(); }
        }
        if (souffleRecent) Son.souffle(1.1, .3);
        souffleRecent = false;
        afficher();
    }

    // ---------- Physique sur dm minutes de jeu (les coefficients sont donnés pour 10 minutes) ----------
    let souffleRecent = false;
    function physique(dm) {
        const f = dm / 10;
        // Xénon 135 : poison produit par la fission (via l'iode 135), brûlé par les neutrons.
        const dt = dm / 60, phi = P / 100;
        iode += dt * LI * (phi - iode);
        xenon += dt * (C_XE * (.05 * phi + .95 * iode) - LX * xenon - B_XE * phi * xenon);
        xenon = Math.max(0, xenon);

        // Puissance : suit la position des barres avec une vitesse limitée (inertie thermique de la chaudière).
        if (chute) {
            P *= Math.pow(.2, f);
            if (P < .5) { P = 0; chute = false; }
        } else {
            const d = (puissanceEquilibre() - P) * (1 - Math.pow(.4, f));
            P = Math.max(0, P + borne(d, -DESCENTE * f, (P < 25 ? MONTEE_DEMARRAGE : MONTEE) * f));
        }

        // Pression du circuit primaire : régulée à 155 bar par le pressuriseur, monte si on dépasse 100 %.
        const exces = Math.max(0, P - 100);
        pression += (P_NOM + 1.6 * exces - pression) * (1 - Math.pow(.6, f));
        if (!vanne && pression >= P_SOUPAPE) {
            vanne = true;
            nbSoupape++;
            Son.clac();
            if (t - derniereSoupape > TOURS_PAR_HEURE) journal('<i class="bi bi-exclamation-triangle-fill text-warning me-1"></i><strong>Soupape du pressuriseur ouverte</strong> (' + virgule(pression, 1) + ' bar) : la vapeur part vers le réservoir de décharge.', 'list-group-item-warning');
        }
        if (vanne) {
            souffleRecent = true;
            derniereSoupape = t;
            pression -= 6 * f;
            if (pression <= P_FERMETURE) vanne = false;
        }
        if (pression >= P_AAR && !chute) {
            chute = true;
            nbAar++;
            w = 0;
            Son.alarme();
            journal('<i class="bi bi-x-octagon-fill text-danger me-1"></i><strong>Arrêt automatique du réacteur !</strong> Pression trop haute (' + virgule(pression, 1) + ' bar) : les barres sont tombées au fond.', 'list-group-item-danger');
        }
    }

    // ---------- Fin d'une tranche de 10 minutes : score, nouvelle météo, bulletin ----------
    function finTranche() {
        // Score de la tranche : production comparée à la demande
        prod[t] = P;
        const ecart = Math.abs(P - dem[t]);
        const r = ecart <= ZONE_VERTE ? 1 : ecart > ZONE_ROUGE ? -1 : 0;
        res[t] = r;
        if (JEU) points += r;
        dernierResultat = r;
        compte[r > 0 ? 'vert' : r < 0 ? 'rouge' : 'neutre']++;
        t++;

        // Nouvelle tranche : la météo réelle bouge, la demande avec
        avancerAlea();
        courant = calculerDemande(t);
        dem[t] = courant.demande;
        const m = courant.meteo;
        if (!tempete && m.vent >= 90) { tempete = true; journal('<i class="bi bi-tornado text-danger me-1"></i><strong>Tempête !</strong> Les éoliennes s’arrêtent par sécurité : il faut plus de nucléaire.', 'list-group-item-warning'); }
        if (tempete && m.vent < 80) { tempete = false; journal('<i class="bi bi-wind me-1"></i>Le vent faiblit, les éoliennes redémarrent.'); }
        if (t % TOURS_PAR_HEURE === 0 && t % TOURS_PAR_JOUR !== 0) {
            const mp = courant.meteoPrev;
            journal('<i class="bi bi-cloud-sun me-1"></i>' + cielTexte(m.nuages, clarte(heureDecimale(t)) < .2) + ' (nuages ' + Math.round(m.nuages * 100) + ' %, prévu ' + Math.round(mp.nuages * 100) + '), '
                + 'vent ' + Math.round(m.vent) + ' km/h (prévu ' + Math.round(mp.vent) + '), ' + Math.round(m.temp) + ' °C → demande <strong>'
                + mw(courant.demande) + ' MW</strong> (' + signe(courant.ecart) + ' % / prévision)');
        }

        if (JEU && points <= 0) finPartie(true);
        else if (t % TOURS_PAR_JOUR === 0) {
            const d = t / TOURS_PAR_JOUR;
            if (JEU && d >= JOURS) finPartie(false);
            else ouvrirBulletin(d);
        }
    }

    // ---------- Courbe : passé (demande, production) et prévision des 24 h à venir ----------
    function dessinerCourbe(svgCourbe, debut, fin, maintenant, mini) {
        const X0 = mini ? 6 : 40, LARG = (mini ? 748 : 700), Y0 = 165, HAUT = 145, n = fin - debut;
        const x = tt => (X0 + (tt - debut) * LARG / n).toFixed(1), y = p => (Y0 - borne(p, 0, 110) * HAUT / 110).toFixed(1);
        let s = '';
        [0, 25, 50, 75, 100].forEach(p => {
            s += '<line x1="' + X0 + '" x2="' + (X0 + LARG) + '" y1="' + y(p) + '" y2="' + y(p) + '" stroke="#dee2e6"/>'
                + (mini ? '' : '<text x="' + (X0 - 5) + '" y="' + (+y(p) + 4) + '" text-anchor="end" font-size="11" fill="#6c757d">' + p + '</text>');
        });
        for (let tt = Math.max(0, debut); tt <= fin; tt++) {
            const m = 480 + tt * 10;
            if (m % 1440 === 480) {
                s += '<line x1="' + x(tt) + '" x2="' + x(tt) + '" y1="' + (Y0 - HAUT - 5) + '" y2="' + Y0 + '" stroke="#adb5bd"/>'
                    + (mini ? '' : '<text x="' + (+x(tt) + 3) + '" y="' + (Y0 - HAUT + 4) + '" font-size="10" fill="#6c757d">jour ' + Math.floor(m / 1440) + '</text>');
            }
            if (m % 180 === 0) {
                s += mini ? '' : '<text x="' + x(tt) + '" y="' + (Y0 + 15) + '" text-anchor="middle" font-size="11" fill="#6c757d">' + (m % 1440 / 60) + 'h</text>';
            }
        }
        // Bande d'une suite de valeurs ±e
        const bande = (de, a, val, e, coul, op) => {
            if (a < de) return '';
            let haut = '', bas = '';
            for (let tt = de; tt <= a; tt++) {
                haut += x(tt) + ',' + y(val(tt) + e) + ' ';
                bas = x(tt) + ',' + y(val(tt) - e) + ' ' + bas;
            }
            return '<polygon points="' + haut + bas + '" fill="' + coul + '" opacity="' + op + '"/>';
        };
        const ligne = (de, a, val, attrs) => {
            if (a < de) return '';
            let d = '';
            for (let tt = de; tt <= a; tt++) d += (tt === de ? 'M' : ' L') + x(tt) + ' ' + y(val(tt));
            return '<path d="' + d + '" fill="none" ' + attrs + '/>';
        };
        const p0 = Math.max(0, debut), pFin = Math.min(maintenant, fin);
        // Avenir : prévision et zone où la demande peut aller (±5 %)
        s += bande(maintenant, fin, prevision, ALEA_MAX, '#6c757d', .12);
        s += ligne(maintenant, fin, prevision, 'stroke="#6c757d" stroke-width="1.5" stroke-dasharray="5 4"');
        // Passé : zones de score autour de la demande réelle
        s += bande(p0, pFin, tt => dem[tt], ZONE_ROUGE, '#ffc107', .15);
        s += bande(p0, pFin, tt => dem[tt], ZONE_VERTE, '#198754', .25);
        s += ligne(p0, pFin, prevision, 'stroke="#6c757d" stroke-width="1" stroke-dasharray="3 4"');
        s += ligne(p0, pFin, tt => dem[tt], 'stroke="#fd7e14" stroke-width="2.5"');
        for (let tt = Math.max(1, p0); tt < pFin; tt++) {
            if (prod[tt] === undefined || prod[tt - 1] === undefined) continue;
            const c = res[tt] > 0 ? '#0d6efd' : res[tt] < 0 ? '#dc3545' : '#6c757d';
            s += '<line x1="' + x(tt - .5) + '" y1="' + y(prod[tt - 1]) + '" x2="' + x(tt + .5) + '" y2="' + y(prod[tt]) + '" stroke="' + c + '" stroke-width="2.5" stroke-linecap="round"/>';
        }
        s += '<line x1="' + x(maintenant) + '" x2="' + x(maintenant) + '" y1="' + (Y0 - HAUT - 5) + '" y2="' + Y0 + '" stroke="#212529" stroke-width="1.5"/>'
            + '<circle cx="' + x(maintenant) + '" cy="' + y(dem[maintenant] !== undefined ? dem[maintenant] : prevision(maintenant)) + '" r="4" fill="#fd7e14"/>'
            + '<circle cx="' + x(maintenant) + '" cy="' + y(P) + '" r="4" fill="#0d6efd"/>';
        svgCourbe.innerHTML = s;
    }

    // ---------- Bulletin, pause, fin ----------
    const btnPause = txt('btnPause');
    function majBoutonPause() {
        btnPause.disabled = bulletinOuvert || fini;
        btnPause.innerHTML = enPause ? '<i class="bi bi-play-fill"></i> Reprendre' : '<i class="bi bi-pause-fill"></i> Pause';
        btnPause.className = 'btn btn-sm ' + (enPause ? 'btn-success' : 'btn-outline-secondary');
    }
    function basculerPause() {
        if (bulletinOuvert || fini) return;
        Son.init();
        enPause = !enPause;
        majBoutonPause();
    }
    btnPause.addEventListener('click', basculerPause);

    function changerVitesse(sens) {
        iVitesse = borne(iVitesse + sens, 0, VITESSES.length - 1);
        afficher();
    }
    txt('btnMoinsVite').addEventListener('click', () => changerVitesse(-1));
    txt('btnPlusVite').addEventListener('click', () => changerVitesse(1));

    function ouvrirBulletin(d) {
        enPause = true;
        bulletinOuvert = true;
        txt('bulletinContenu').innerHTML = texteBulletin(d);
        dessinerCourbe(txt('bulletinCourbe'), t, t + 2 * TOURS_PAR_JOUR, t);
        txt('bulletinCourbe').style.display = '';
        txt('btnContinuer').innerHTML = d === 0 ? '<i class="bi bi-play-fill"></i> Démarrer le jeu' : '<i class="bi bi-play-fill"></i> Commencer la journée';
        txt('bulletin').hidden = false;
        majBoutonPause();
    }
    function fermerBulletin() {
        Son.init();
        if (fini) { location.reload(); return; }
        bulletinOuvert = false;
        txt('bulletin').hidden = true;
        enPause = false;
        majBoutonPause();
    }
    txt('btnContinuer').addEventListener('click', fermerBulletin);

    function finPartie(elimine) {
        fini = true;
        enPause = true;
        bulletinOuvert = true;
        const h = n => virgule(n / TOURS_PAR_HEURE, 1).replace(',0', '') + ' h';
        txt('bulletinContenu').innerHTML = (elimine
            ? '<h2 class="h4"><i class="bi bi-emoji-frown-fill text-danger me-2"></i>Éliminé ! Plus de points au bout de ' + horloge(t) + '</h2>'
                + '<p>Le réseau n’a pas reçu l’électricité demandée trop souvent. Entraîne-toi dans l’onglet « Apprendre » puis retente ta chance.</p>'
            : '<h2 class="h4"><i class="bi bi-trophy-fill text-warning me-2"></i>Fin de la partie : ' + JOURS + ' jours de production</h2>')
            + '<p class="display-6">' + points.toLocaleString('fr-FR') + ' points</p>'
            + '<ul><li><span class="badge bg-success">vert</span> ' + h(compte.vert) + ' à ' + ZONE_VERTE + ' % près (+1 par tranche)</li>'
            + '<li><span class="badge bg-secondary">neutre</span> ' + h(compte.neutre) + '</li>'
            + '<li><span class="badge bg-danger">rouge</span> ' + h(compte.rouge) + ' à plus de ' + ZONE_ROUGE + ' % (−1 par tranche)</li>'
            + '<li>' + nbSoupape + ' ouverture(s) de soupape, ' + nbAar + ' arrêt(s) automatique(s)</li></ul>';
        txt('bulletinCourbe').style.display = 'none';
        txt('btnContinuer').innerHTML = '<i class="bi bi-arrow-repeat"></i> Rejouer';
        txt('bulletin').hidden = false;
        majBoutonPause();
    }

    // ---------- Affichage des valeurs ----------
    function afficher() {
        const tt = t + minutes / 10, c = calculerDemande(tt), m = c.meteo, mp = c.meteoPrev, tp = temperatures(), pc = Math.min(1, P / 100);
        txt('horloge').textContent = horloge(t + minutes / 10);
        txt('valTemps').textContent = VITESSES[iVitesse].nom;
        txt('btnMoinsVite').disabled = iVitesse === 0;
        txt('btnPlusVite').disabled = iVitesse === VITESSES.length - 1;
        const badge = txt('valPoints');
        badge.textContent = points.toLocaleString('fr-FR');
        badge.className = 'badge fs-4 ' + (dernierResultat > 0 ? 'bg-success' : dernierResultat < 0 ? 'bg-danger' : 'bg-secondary');
        txt('valDemande').textContent = mw(c.demande);
        txt('valDemandePct').textContent = virgule(c.demande, 1);
        txt('valPrevision').textContent = mw(prevision(tt + TOURS_PAR_HEURE)) + ' MW';
        txt('valAlea').textContent = '(±' + ALEA_MAX + ' %)';
        const ecart = P - c.demande, zone = Math.abs(ecart) <= ZONE_VERTE ? 'success' : Math.abs(ecart) > ZONE_ROUGE ? 'danger' : 'secondary';
        txt('valProd').textContent = mw(P);
        txt('valProd').className = 'text-' + zone;
        const z = txt('valZone');
        z.textContent = signe(ecart) + ' %';
        z.className = 'badge bg-' + zone;

        // Météo en direct
        const hf = heureDecimale(t), nuit = clarte(hf) < .2;
        txt('meteoIcone').className = 'bi fs-1 ' + (nuit ? (m.nuages > .55 ? 'bi-cloud-moon' : 'bi-moon-stars') :
            m.nuages < .25 ? 'bi-sun text-warning' : m.nuages < .55 ? 'bi-cloud-sun text-warning' : m.nuages < .8 ? 'bi-cloud' : 'bi-clouds');
        txt('meteoCiel').textContent = nuit ? 'nuit, ' + cielTexte(m.nuages, true) : cielTexte(m.nuages);
        txt('meteoNuages').textContent = Math.round(m.nuages * 100);
        txt('meteoNuagesPrev').textContent = Math.round(mp.nuages * 100);
        txt('meteoVent').textContent = Math.round(m.vent);
        txt('meteoVentPrev').textContent = Math.round(mp.vent);
        txt('meteoVentTexte').textContent = ventTexte(m.vent);
        txt('barVent').style.width = Math.min(100, m.vent / 1.1) + '%';
        txt('barVent').className = 'progress-bar ' + (m.vent >= 90 ? 'bg-danger' : m.vent >= 60 ? 'bg-warning' : 'bg-info');
        txt('meteoTemp').textContent = Math.round(m.temp);
        txt('meteoTempPrev').textContent = Math.round(mp.temp);
        const eff = (id, v) => {
            const e = txt(id);
            e.textContent = signe(v) + ' %';
            e.className = Math.abs(v) < .05 ? 'text-muted' : v > 0 ? 'text-danger' : 'text-success';
        };
        eff('effSolaire', c.effets.solaire);
        eff('effEolien', c.effets.eolien);
        eff('effChauffage', c.effets.chauffage);
        eff('effConso', c.effets.conso);
        eff('effTotal', c.ecart);
        txt('effBorne').hidden = Math.abs(c.brut) <= ALEA_MAX;

        txt('valRetrait').textContent = virgule(w * 100, 1);
        txt('barRetrait').style.width = (w * 100) + '%';
        txt('valEquilibre').textContent = Math.round(puissanceEquilibre());
        txt('valXenon').textContent = virgule(K_XE * xenon, 1);
        txt('valPuissance').textContent = virgule(P, 1);
        txt('valThermique').textContent = mw(P * 3);
        txt('valElectricite').textContent = mw(P);
        txt('valVitesse').textContent = (P < 5 ? Math.round(P / 5 * 150) * 10 : 1500).toLocaleString('fr-FR');

        txt('valPression').textContent = virgule(pression, 1);
        txt('curseurPression').style.left = borne((pression - 140) / (175 - 140), 0, 1) * 100 + '%';
        const etat = txt('etatPression');
        if (chute) { etat.textContent = 'Arrêt automatique'; etat.className = 'badge bg-danger'; }
        else if (vanne) { etat.textContent = 'Soupape ouverte !'; etat.className = 'badge bg-danger'; }
        else if (pression >= P_ASPERSION) { etat.textContent = 'Aspersion du pressuriseur'; etat.className = 'badge bg-warning text-dark'; }
        else { etat.textContent = 'Normale'; etat.className = 'badge bg-success'; }
        txt('valTchaude').textContent = virgule(tp.chaude, 1);
        txt('valTfroide').textContent = virgule(tp.froide, 1);
        txt('valMarge').textContent = virgule(tp.ebullition - tp.chaude, 1);
        txt('valTchaude').parentElement.className = tp.chaude > 324.5 ? 'text-danger fw-bold' : '';

        const tVap = T_FROIDE - 13 * pc, pVap = 70.6 - 12.9 * pc;
        txt('valTvapeur').textContent = Math.round(tVap);
        txt('valPvapeur').textContent = virgule(pVap, 1);
        txt('valTalim').textContent = Math.round(P < 2 ? 60 : 140 + 80 * pc);
        txt('valCondenseur').textContent = Math.round(25 + 8 * pc);
        txt('valRiviereSortie').textContent = virgule(12 + 10 * pc, 1);

        // Étiquettes sur le schéma
        txt('lblChaude').textContent = Math.round(tp.chaude) + ' °C';
        txt('lblFroide').textContent = Math.round(tp.froide) + ' °C';
        txt('lblPression').textContent = Math.round(pression) + ' bar';
        txt('lblVapeur').textContent = Math.round(tVap) + ' °C · ' + Math.round(pVap) + ' bar';
        txt('lblAlim').textContent = txt('valTalim').textContent + ' °C';
        txt('lblRiviere').textContent = '12 → ' + Math.round(12 + 10 * pc) + ' °C';
        txt('lblVent').textContent = Math.round(m.vent) + ' km/h' + (m.vent >= 90 ? ' : arrêt' : '');

        dessinerCourbe(txt('courbe'), t - VUE_PASSE, t + VUE_AVENIR, t);
        dessinerCourbe(txt('courbeMini'), t, t + 6 * TOURS_PAR_HEURE, t, true);
    }

    // ---------- Ciel : soleil, nuages, éoliennes ----------
    const soleil = txt('soleil');
    const nuagesG = txt('nuagesCiel');
    const nuagesCiel = [];
    for (let i = 0; i < 6; i++) {
        const g = el('g', {}, nuagesG);
        const taille = .7 + Math.random() * .7;
        [[0, 0, 34, 15], [-22, 6, 22, 11], [24, 5, 24, 12], [6, -10, 20, 13]].forEach(([dx, dy, rx, ry]) =>
            el('ellipse', {cx: dx * taille, cy: dy * taille, rx: rx * taille, ry: ry * taille, fill: '#fff'}, g));
        nuagesCiel.push({g, x: Math.random() * 1300 - 100, y: 40 + Math.random() * 130, rang: i});
    }
    const eoliennesG = txt('eoliennes');
    const eoliennes = [];
    [[668, 322, 78], [728, 318, 52]].forEach(([cx, by, h]) => {
        const g = el('g', {}, eoliennesG);
        el('polygon', {points: [cx - h * .03, by, cx - h * .012, by - h, cx + h * .012, by - h, cx + h * .03, by].join(' '), fill: '#f2f4f6', stroke: '#9aa3ab', 'stroke-width': .8}, g);
        const rotorE = el('g', {}, g);
        for (let i = 0; i < 3; i++) {
            el('path', {d: 'M' + cx + ' ' + (by - h) + ' l' + (-h * .035) + ' ' + (-h * .08) + ' L' + cx + ' ' + (by - h - h * .5) + ' l' + (h * .02) + ' ' + (h * .42) + ' Z',
                fill: '#f7f9fa', stroke: '#9aa3ab', 'stroke-width': .7, transform: 'rotate(' + i * 120 + ' ' + cx + ' ' + (by - h) + ')'}, rotorE);
        }
        el('circle', {cx, cy: by - h, r: h * .035, fill: '#cfd6dc', stroke: '#7d868e', 'stroke-width': .7}, g);
        eoliennes.push({rotor: rotorE, cx, cy: by - h, angle: Math.random() * 120});
    });

    // ---------- Animation ----------
    const rotor = document.getElementById('motifRotor');
    const aubes = document.getElementById('motifAubes');
    const vagues = document.getElementById('vagues');
    const lueurCuve = document.getElementById('lueurCuve');
    const eauCuve = document.getElementById('eauCuve');
    const panache = txt('panache');
    const nuagesPanache = Array.from(panache.querySelectorAll('circle'));
    let decalRotor = 0, decalAubes = 0, decalVagues = 0, decalElec = 0;
    const decalFlux = {vapeur: 0, secondaire: 0, riviere: 0, primaire: 0};
    let avant = performance.now(), cumul = 0, prochainGrincement = 0, pAff = 0, vanneAff = 0;
    let ventAff = courant.meteo.vent, nuagesAff = courant.meteo.nuages, heureAff = heureDecimale(0);

    function melange(a, b, t) {  // couleurs '#rrggbb' -> '#rrggbb'
        const ca = parseInt(a.slice(1), 16), cb = parseInt(b.slice(1), 16);
        const r = Math.round(((ca >> 16) & 255) * (1 - t) + ((cb >> 16) & 255) * t);
        const g = Math.round(((ca >> 8) & 255) * (1 - t) + ((cb >> 8) & 255) * t);
        const bl = Math.round((ca & 255) * (1 - t) + (cb & 255) * t);
        return '#' + [r, g, bl].map(v => v.toString(16).padStart(2, '0')).join('');
    }

    function image(maintenant) {
        const ecoule = (maintenant - avant) / 1000;
        const dt = Math.min(.1, ecoule);
        avant = maintenant;

        // Le temps du jeu avance d'une tranche de 10 minutes par seconde réelle.
        if (!enPause && !fini) {
            cumul += Math.min(1.5, ecoule);
            while (cumul >= 1 && !enPause) { cumul -= 1; tour(); }
        } else {
            cumul = 0;
        }

        // Grincements de dilatation quand le circuit primaire surchauffe
        const tp = temperatures();
        if (!enPause && tp.chaude > 324.5 && maintenant > prochainGrincement) {
            const force = borne((tp.chaude - 324.5) / 8, 0, 1);
            Son.dilatation(force);
            prochainGrincement = maintenant + (2600 - 1800 * force) * (.6 + Math.random() * .8);
        }

        // Ciel : jour / nuit, soleil, nuages poussés par le vent, éoliennes
        const lisse = 1 - Math.exp(-dt / .6);
        const hCible = heureDecimale(t + (minutes + (enPause ? 0 : cumul * VITESSES[iVitesse].min)) / 10);
        heureAff = Math.abs(hCible - heureAff) > 2 ? hCible : lerp(heureAff, hCible, lisse);
        ventAff = lerp(ventAff, courant.meteo.vent, lisse);
        nuagesAff = lerp(nuagesAff, courant.meteo.nuages, lisse);
        const jourF = clarte(heureAff);
        const gris = nuagesAff * .6;
        txt('cielHaut').setAttribute('stop-color', melange('#0b1d3a', melange('#8ec5f0', '#8c9aa6', gris), jourF));
        txt('cielBas').setAttribute('stop-color', melange('#34507a', '#e3f1fb', jourF));
        txt('nuit').setAttribute('opacity', ((1 - jourF) * .45).toFixed(2));
        const fs = (heureAff - 8) / 9;
        if (fs > 0 && fs < 1) {
            soleil.setAttribute('cx', (140 + fs * 560).toFixed(1));
            soleil.setAttribute('cy', (310 - Math.sin(Math.PI * fs) * 250).toFixed(1));
            soleil.setAttribute('opacity', '1');
        } else {
            soleil.setAttribute('opacity', '0');
        }
        const coulNuage = melange('#4b5a70', melange('#ffffff', '#9aa5b1', borne((nuagesAff - .55) * 2.2, 0, 1)), Math.max(.15, jourF));
        nuagesCiel.forEach(n => {
            n.x += dt * (4 + ventAff * .9);
            if (n.x > 1280) { n.x = -90; n.y = 40 + Math.random() * 130; }
            n.g.setAttribute('transform', 'translate(' + n.x.toFixed(1) + ' ' + n.y.toFixed(1) + ')');
            n.g.setAttribute('opacity', (borne(nuagesAff * 6.5 - n.rang, 0, 1) * .95).toFixed(2));
            n.g.setAttribute('fill', coulNuage);
            Array.from(n.g.children).forEach(e => e.setAttribute('fill', coulNuage));
        });
        const vRotor = ventAff < 10 || ventAff >= 90 ? 0 : Math.min(1, ventAff / 60) * 300;  // degrés par seconde
        eoliennes.forEach(e => {
            e.angle = (e.angle + dt * vRotor) % 360;
            e.rotor.setAttribute('transform', 'rotate(' + e.angle.toFixed(1) + ' ' + e.cx + ' ' + e.cy + ')');
        });

        pAff += (P - pAff) * (1 - Math.exp(-dt / .5));
        const p = Math.min(1.2, pAff / 100), p1 = Math.min(1, p);
        const surchauffe = borne((tp.chaude - 323) / 10, 0, 1);

        barres.setAttribute('transform', 'translate(0 ' + (10 + (1 - w) * 95) + ')');
        lueurCuve.setAttribute('opacity', (p1 * .95).toFixed(3));
        eauCuve.setAttribute('fill', surchauffe > 0 ? melange('#3fb6f0', '#e8553a', surchauffe) : melange('#2f7fc0', '#3fb6f0', p1));
        const coulComb = surchauffe > 0 ? melange('#ffd54a', '#ff5a1f', surchauffe) : melange('#b08a2e', '#ffd54a', p1);
        combustible.forEach(c => c.setAttribute('fill', coulComb));
        lueurs.forEach(l => {
            l.setAttribute('opacity', (p1 * .8).toFixed(3));
            l.setAttribute('stroke', surchauffe > 0 ? melange('#8fe9ff', '#ff6a3d', surchauffe) : '#8fe9ff');
        });

        // Panache de vapeur au-dessus de la soupape
        vanneAff += ((vanne ? 1 : 0) - vanneAff) * (1 - Math.exp(-dt / .25));
        panache.setAttribute('opacity', vanneAff.toFixed(2));
        nuagesPanache.forEach((c, i) => {
            const phase = (maintenant / 700 + i / nuagesPanache.length) % 1;
            c.setAttribute('cy', (150 - phase * 45).toFixed(1));
            c.setAttribute('cx', (921 + Math.sin(i * 2.3 + phase * 4) * 6 * phase).toFixed(1));
            c.setAttribute('r', (4 + phase * 12).toFixed(1));
            c.setAttribute('opacity', (1 - phase).toFixed(2));
        });

        // Rotation de l'alternateur et de la turbine : les rayures défilent.
        const tourne = pAff < 5 ? pAff / 5 : 1;  // couplé au réseau : 1 500 tr/min
        decalRotor = (decalRotor + dt * tourne * 260) % 12;
        decalAubes = (decalAubes + dt * tourne * 200) % 14;
        rotor.setAttribute('patternTransform', 'translate(0 ' + decalRotor + ')');
        aubes.setAttribute('patternTransform', 'translate(0 ' + decalAubes + ')');
        decalVagues = (decalVagues + dt * 12) % 60;
        vagues.setAttribute('patternTransform', 'translate(' + decalVagues + ' 0)');

        // Vitesse de l'eau / de la vapeur dans chaque circuit (pixels par seconde).
        const vitesse = {primaire: 45, riviere: 35, secondaire: 45 * p1, vapeur: 90 * p1};
        for (const k in decalFlux) decalFlux[k] -= dt * vitesse[k];
        flux.forEach(f => {
            f.path.setAttribute('stroke-dashoffset', decalFlux[f.type].toFixed(1));
            if (f.type === 'vapeur' || f.type === 'secondaire') f.path.setAttribute('opacity', (.65 * Math.min(1, p * 5)).toFixed(2));
        });
        decalElec -= dt * 160 * p1;
        cablesFlux.forEach(c => {
            c.setAttribute('stroke-dashoffset', decalElec.toFixed(1));
            c.setAttribute('opacity', Math.min(1, p * 4).toFixed(2));
        });
        pompes.forEach(pp => {
            pp.angle = (pp.angle + dt * 360 * (pp.type === 'secondaire' ? 1.5 * p1 : 1.5)) % 360;
            pp.roue.setAttribute('transform', 'rotate(' + pp.angle.toFixed(1) + ' ' + pp.cx + ' ' + pp.cy + ')');
        });
        bulles.forEach(b => {
            b.y -= dt * (15 + 60 * Math.random()) * p1;
            if (b.y < 298) { b.y = 418; b.x = 766 + Math.random() * 68; }
            b.c.setAttribute('cx', b.x.toFixed(1));
            b.c.setAttribute('cy', b.y.toFixed(1));
            b.c.setAttribute('opacity', (.8 * Math.min(1, p * 5)).toFixed(2));
        });
        requestAnimationFrame(image);
    }

    afficher();
    ouvrirBulletin(0);
    requestAnimationFrame(image);
})();

// Aides communes aux exercices.
// Champs.fin(resultClass) joue la musique de fin (vert ou orange).
// Sons : Champs.bip(true) = deux notes qui montent (bonne réponse), Champs.bip(false) = les mêmes qui descendent (faute).
// Navigation au clavier dans la zone marquée data-champs :
// - le premier champ vide est sélectionné au début de chaque question et après une erreur ;
// - flèche droite / gauche : champ (ou choix de réponse) suivant / précédent ;
// - Entrée dans une case : passe à la prochaine case vide, ou valide s'il n'en reste plus.
window.Champs = (function () {
    function visibles(zone) {
        return Array.from(zone.querySelectorAll('input, button[data-choix]'))
            .filter(el => !el.disabled && el.offsetParent !== null && el.type !== 'hidden');
    }

    function vide(el) {
        return el.tagName === 'INPUT' && el.value === '';
    }

    function aller(el) {
        el.focus();
        if (el.tagName === 'INPUT') {
            try { el.select(); } catch (e) { /* type number : rien à sélectionner */ }
        }
    }

    // Appelé par x-effect quand la question change ou que la saisie est débloquée.
    function premier() {
        setTimeout(() => {
            const zone = document.querySelector('[data-champs]');
            if (!zone) return;
            const champs = visibles(zone);
            if (champs.length === 0) return;
            aller(champs.find(vide) || champs[0]);
        }, 0);
    }

    // Le curseur est-il au bord du texte ? (les champs number n'ont pas de curseur accessible)
    function auBord(el, droite) {
        if (el.tagName !== 'INPUT') return true;
        let debut;
        let fin;
        try {
            debut = el.selectionStart;
            fin = el.selectionEnd;
        } catch (e) {
            return true;
        }
        if (debut === null || debut !== fin) return true;
        return droite ? debut >= el.value.length : debut === 0;
    }

    document.addEventListener('keydown', ev => {
        const el = ev.target;
        const zone = el.closest && el.closest('[data-champs]');
        if (!zone || ev.altKey || ev.ctrlKey || ev.metaKey) return;
        const champs = visibles(zone);
        const i = champs.indexOf(el);
        if (i < 0) return;
        if (ev.key === 'ArrowRight' || ev.key === 'ArrowLeft') {
            const droite = ev.key === 'ArrowRight';
            if (!auBord(el, droite)) return;
            const cible = champs[i + (droite ? 1 : -1)];
            ev.preventDefault();
            if (cible) aller(cible);
        } else if (ev.key === 'Enter' && el.tagName === 'INPUT') {
            ev.preventDefault();
            const cases = champs.filter(c => c.tagName === 'INPUT');
            const k = cases.indexOf(el);
            const suivante = cases.slice(k + 1).concat(cases.slice(0, k)).find(vide);
            if (el.value !== '' && suivante) {
                aller(suivante);
                return;
            }
            const valider = Array.from(zone.querySelectorAll('button[type=submit]'))
                .find(b => b.offsetParent !== null);
            if (valider && !valider.disabled) valider.click();
        }
    });

    let audio = null;

    function note(frequence, debut, duree) {
        const osc = audio.createOscillator();
        const gain = audio.createGain();
        osc.type = 'triangle';
        osc.frequency.value = frequence;
        const t = audio.currentTime + debut;
        gain.gain.setValueAtTime(0.0001, t);
        gain.gain.exponentialRampToValueAtTime(0.25, t + 0.01);
        gain.gain.exponentialRampToValueAtTime(0.0001, t + duree);
        osc.connect(gain).connect(audio.destination);
        osc.start(t);
        osc.stop(t + duree + 0.02);
    }

    function bip(bon) {
        try {
            const Ctx = window.AudioContext || window.webkitAudioContext;
            if (!Ctx) return;
            audio = audio || new Ctx();
            if (audio.state === 'suspended') audio.resume();
            const DO = 523.25;
            const SOL = 783.99;
            note(bon ? DO : SOL, 0, 0.14);
            note(bon ? SOL : DO, 0.13, 0.2);
        } catch (e) {
            /* pas de son disponible : on ignore */
        }
    }

    // Musique de fin selon la couleur du résultat : vert (10/10) ou orange (7 à 9).
    const MUSIQUES = {
        'bg-success': '/audio/Victoire-%C3%89toil%C3%A9e.mp3',
        'bg-warning': '/audio/Cap-Champions.mp3'
    };

    function fin(classeResultat) {
        const url = MUSIQUES[classeResultat];
        if (!url) return;
        try {
            const p = new Audio(url).play();
            if (p && p.catch) p.catch(() => { /* lecture refusée par le navigateur */ });
        } catch (e) {
            /* pas de son disponible : on ignore */
        }
    }

    return {premier, bip, fin};
})();

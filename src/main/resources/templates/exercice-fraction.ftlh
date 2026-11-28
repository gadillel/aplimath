<#import "layout.ftlh" as layout>
<@layout.page title="${title}" active="algebre">
<div x-data="exerciceFraction(${questionsJson}, '${mode}', ${seconde}, ${marathon?c})">    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-6">

            <div class="d-flex justify-content-between align-items-center mb-3">
                <span class="badge bg-primary fs-6" x-show="!marathon" x-text="'Question ' + (index + 1) + ' / ' + questions.length"></span>
                <span class="badge bg-primary fs-6" x-show="marathon" x-text="'Opération ' + (index + 1)"></span>
                <#if mode == "chrono">
                <span class="badge fs-6" :class="behind && !marathon ? 'bg-danger' : 'bg-success'">
                    <i class="bi bi-stopwatch me-1"></i><span x-text="remainingText"></span>
                </span>
                </#if>
            </div>

            <#if mode == "chrono">
            <div class="progress mb-4" style="height: 12px;">
                <div class="progress-bar" :class="behind && !marathon ? 'bg-danger' : 'bg-success'"
                     x-bind:style="'width:' + progress + '%'"></div>
            </div>
            </#if>

            <div x-show="!finished">
                <@layout.aideClavier flechesShow="avecDen"/>
            </div>

            <div class="card shadow-sm" x-show="!finished" x-bind:class="wrong ? 'border-danger border-2 shadow-lg' : ''"
                 data-champs x-effect="index; blocked; finished; Champs.premier()">
                <div class="card-body text-center p-5">
                    <div class="text-muted mb-3" x-text="consigne"></div>
                    <div x-show="current.k === 'lire'">
                        <div class="mb-4 d-flex justify-content-center" x-html="figure"></div>
                    </div>
                    <div class="mb-4" x-show="current.k === 'addition'">
                        <div class="d-flex align-items-center justify-content-center gap-3 mb-2">
                            <span x-html="tarte(current.a, current.da, 110)"></span>
                            <span class="display-6 fw-bold">+</span>
                            <span x-html="tarte(current.b, current.db, 110)"></span>
                        </div>
                        <div class="display-5 fw-bold d-flex align-items-center justify-content-center gap-3">
                            <span class="frac"><span x-text="current.a"></span><span x-text="current.da"></span></span>
                            <span>+</span>
                            <span class="frac"><span x-text="current.b"></span><span x-text="current.db"></span></span>
                        </div>
                    </div>
                    <div class="text-danger fw-bold mb-2" x-show="wrong">Mauvaise réponse, essayez encore !</div>
                    <div class="text-muted small mb-2" x-show="mode === 'libre' && attemptsLeft > 0 && !wrong"
                         x-text="'Essais restants : ' + attemptsLeft"></div>
                    <form x-on:submit.prevent="submit()">
                        <div x-show="current.k === 'lire'">
                            <div class="d-flex justify-content-center mb-3">
                                <div class="d-flex flex-column align-items-center frac-input">
                                    <input type="text" class="form-control form-control-lg text-center"
                                           x-model="answer" inputmode="numeric" autocomplete="off"
                                           x-ref="numInput" placeholder="?" x-bind:disabled="blocked" aria-label="Numérateur">
                                    <div class="frac-bar"></div>
                                    <div class="display-5 fw-bold" x-show="!avecDen" x-text="current.d"></div>
                                    <input type="text" class="form-control form-control-lg text-center" x-show="avecDen"
                                           x-model="answerDen" inputmode="numeric" autocomplete="off"
                                           x-ref="denInput" placeholder="?" x-bind:disabled="blocked" aria-label="Dénominateur">
                                </div>
                            </div>
                        </div>
                        <div class="mb-3" x-show="current.k === 'addition'">
                            <div class="d-flex align-items-center justify-content-center gap-3 mb-3">
                                <span class="display-6 fw-bold">=</span>
                                <div class="d-flex flex-column align-items-center frac-input frac-petite">
                                    <input type="text" class="form-control form-control-lg text-center" x-model="etapes[0]" inputmode="numeric" autocomplete="off"
                                           x-bind:disabled="blocked" placeholder="?" aria-label="Numérateur de la 1re fraction">
                                    <div class="frac-bar"></div>
                                    <input type="text" class="form-control form-control-lg text-center" x-model="etapes[1]" inputmode="numeric" autocomplete="off"
                                           x-bind:disabled="blocked" placeholder="?" aria-label="Dénominateur de la 1re fraction">
                                </div>
                                <span class="display-6 fw-bold">+</span>
                                <div class="d-flex flex-column align-items-center frac-input frac-petite">
                                    <input type="text" class="form-control form-control-lg text-center" x-model="etapes[2]" inputmode="numeric" autocomplete="off"
                                           x-bind:disabled="blocked" placeholder="?" aria-label="Numérateur de la 2e fraction">
                                    <div class="frac-bar"></div>
                                    <input type="text" class="form-control form-control-lg text-center" x-model="etapes[3]" inputmode="numeric" autocomplete="off"
                                           x-bind:disabled="blocked" placeholder="?" aria-label="Dénominateur de la 2e fraction">
                                </div>
                            </div>
                            <div class="d-flex align-items-center justify-content-center gap-3">
                                <span class="display-6 fw-bold">=</span>
                                <div class="d-flex flex-column align-items-center frac-input frac-petite">
                                    <input type="text" class="form-control form-control-lg text-center" x-model="etapes[4]" inputmode="numeric" autocomplete="off"
                                           x-bind:disabled="blocked" placeholder="?" aria-label="Numérateur du résultat">
                                    <div class="frac-bar"></div>
                                    <input type="text" class="form-control form-control-lg text-center" x-model="etapes[5]" inputmode="numeric" autocomplete="off"
                                           x-bind:disabled="blocked" placeholder="?" aria-label="Dénominateur du résultat">
                                </div>
                            </div>
                        </div>
                        <button type="submit" class="btn btn-primary w-100" x-bind:disabled="blocked">Valider</button>
                    </form>
                </div>
            </div>

            <div class="card shadow-sm" x-show="finished">
                <div class="card-body text-center p-5">
                    <div class="result-circle mb-3" x-bind:class="resultClass">
                        <i class="bi bi-check-lg"></i>
                    </div>
                    <h2 class="mb-3" x-text="resultTitle"></h2>
                    <template x-if="!marathon">
                        <p class="fs-5 mb-4">
                            Bonnes réponses : <strong x-text="correct"></strong> / <span x-text="questions.length"></span>
                        </p>
                    </template>
                    <template x-if="marathon">
                        <p class="fs-5 mb-1">
                            <strong x-text="correct"></strong> bonnes réponses en 20 secondes
                        </p>
                        <p class="text-muted small mb-4">
                            Votre score est enregistré dans le classement.
                        </p>
                    </template>
                    <a href="/algebre/${operation}?niveau=${niveau}" class="btn btn-outline-primary">Autres exercices</a>
                </div>
            </div>
        </div>
    </div>
</div>

<style>
    .frac {
        display: inline-flex;
        flex-direction: column;
        align-items: center;
        line-height: 1.1;
    }
    .frac > span:first-child {
        border-bottom: 4px solid currentColor;
        padding: 0 .2em;
    }
    .frac-input input {
        width: 90px;
    }
    .frac-petite input {
        width: 70px;
    }
    .frac-petite .frac-bar {
        width: 84px;
    }
    .frac-bar {
        width: 110px;
        border-top: 4px solid #212529;
        margin: .4rem 0;
    }
    .result-circle {
        width: 72px;
        height: 72px;
        border-radius: 50%;
        margin-left: auto;
        margin-right: auto;
        color: #fff;
        font-size: 2.2rem;
        display: flex;
        align-items: center;
        justify-content: center;
        box-shadow: 0 4px 8px rgba(0, 0, 0, .2);
    }
</style>

<script>
    document.addEventListener('alpine:init', () => {
        Alpine.data('exerciceFraction', (questions, mode, seconde, marathon = false) => ({
            questions,
            mode,
            seconde,
            marathon,
            index: 0,
            answer: '',
            answerDen: '',
            etapes: ['', '', '', '', '', ''],
            correct: 0,
            elapsed: 0,
            timer: null,
            finished: false,
            wrong: false,
            blocked: false,
            attemptsLeft: mode === 'chrono' ? 1 : 3,

            init() {
                this.focusInput();
                if (this.mode === 'chrono') {
                    this.timer = setInterval(() => {
                        this.elapsed++;
                        if (this.elapsed >= this.total) {
                            this.finish();
                        }
                    }, 1000);
                }
            },

            get total() {
                if (this.marathon) {
                    return this.seconde;
                }
                return this.questions.length * this.seconde;
            },

            get current() {
                return this.questions[this.index % this.questions.length];
            },

            get consigne() {
                if (this.current.k === 'lire') return this.current.den ? 'Quelle fraction de la tarte est coloriée ?' : 'Combien de parts de la tarte sont coloriées ?';
                return 'Mets les deux fractions au même dénominateur, puis additionne-les.';
            },

            get avecDen() {
                return this.current.k === 'addition' || this.current.den === true;
            },

            get figure() {
                return this.current.k === 'lire' ? this.tarte(this.current.n, this.current.d, 200) : '';
            },

            // Tarte (disque SVG) coupée en d parts égales dont n sont coloriées.
            tarte(n, d, taille) {
                const fill = i => i < n ? '#fd7e14' : '#ffffff';
                let parts = '';
                const r = 90, cx = 100, cy = 100;
                for (let i = 0; i < d; i++) {
                    const a0 = 2 * Math.PI * i / d - Math.PI / 2;
                    const a1 = 2 * Math.PI * (i + 1) / d - Math.PI / 2;
                    const x0 = cx + r * Math.cos(a0), y0 = cy + r * Math.sin(a0);
                    const x1 = cx + r * Math.cos(a1), y1 = cy + r * Math.sin(a1);
                    const large = (a1 - a0) > Math.PI ? 1 : 0;
                    parts += '<path d="M' + cx + ',' + cy + ' L' + x0 + ',' + y0 + ' A' + r + ',' + r + ' 0 ' + large + ' 1 '
                        + x1 + ',' + y1 + ' Z" fill="' + fill(i) + '" stroke="#212529" stroke-width="3"/>';
                }
                return '<svg width="' + taille + '" height="' + taille + '" viewBox="0 0 200 200">' + parts + '</svg>';
            },

            focusInput() {
                Champs.premier();
            },

            get remaining() {
                return Math.max(0, this.total - this.elapsed);
            },

            get remainingText() {
                const m = Math.floor(this.remaining / 60);
                const s = this.remaining % 60;
                return m + ':' + String(s).padStart(2, '0');
            },

            get progress() {
                return Math.min(100, Math.round((this.elapsed / this.total) * 100));
            },

            get behind() {
                return this.elapsed > this.seconde * (this.index + 1);
            },

            get resultTitle() {
                if (this.mode === 'chrono' && this.elapsed >= this.total) {
                    return 'Temps écoulé !';
                }
                return this.correct === this.questions.length ? 'Excellent ! 🎉' : 'Exercice terminé';
            },

            get resultClass() {
                if (this.correct >= 10) return 'bg-success';
                if (this.correct >= 7) return 'bg-warning';
                return 'bg-danger';
            },

            submit() {
                if (this.blocked || this.finished) return;
                if (this.current.k === 'addition') {
                    this.submitAddition();
                    return;
                }
                const num = String(this.answer ?? '').replace(/\s/g, '');
                const den = String(this.answerDen ?? '').replace(/\s/g, '');
                const avecDen = this.avecDen;
                if (num === '') return;
                if (avecDen && den === '') {
                    this.$refs.denInput.focus();
                    return;
                }
                const ok = /^\d+$/.test(num) && Number(num) === this.current.answer
                    && (!avecDen || (/^\d+$/.test(den) && Number(den) === this.current.d));
                this.verdict(ok);
            },

            /*
             * Niveau 3 : a/da + b/db = n1/d1 + n2/d2 = nr/dr.
             * Chaque fraction transformée doit être égale à celle de départ, avec le même dénominateur
             * pour les deux (6/8 + 4/8 ou 3/4 + 2/4 pour 3/4 + 1/2) ; le résultat doit être égal à la somme,
             * simplifié ou non. Seuls les groupes faux sont effacés après une erreur.
             */
            submitAddition() {
                const v = this.etapes.map(x => String(x ?? '').replace(/\s/g, ''));
                if (v.some(x => x === '')) return;
                if (v.some(x => !/^\d+$/.test(x))) {
                    this.verdict(false, [0, 1, 2]);
                    return;
                }
                const [n1, d1, n2, d2, nr, dr] = v.map(Number);
                const q = this.current;
                const egal = (n, d, a, b) => d > 0 && n * b === a * d;
                const faux = [];
                if (!egal(n1, d1, q.a, q.da)) faux.push(0);
                if (!egal(n2, d2, q.b, q.db) || d1 !== d2) faux.push(1);
                if (!egal(nr, dr, q.a * q.db + q.b * q.da, q.da * q.db)) faux.push(2);
                this.verdict(faux.length === 0, faux);
            },

            verdict(ok, groupesFaux = [0, 1, 2]) {
                if (ok) {
                    this.correct++;
                    Champs.bip(true);
                    this.next();
                } else {
                    this.attemptsLeft--;
                    Champs.bip(false);
                    this.wrong = true;
                    this.blocked = true;
                    this.answer = '';
                    this.answerDen = '';
                    groupesFaux.forEach(g => {
                        this.etapes[2 * g] = '';
                        this.etapes[2 * g + 1] = '';
                    });
                    setTimeout(() => {
                        this.wrong = false;
                        if (this.attemptsLeft <= 0) {
                            this.next();
                        } else {
                            this.blocked = false;
                            this.focusInput();
                        }
                    }, 1000);
                }
            },

            next() {
                this.answer = '';
                this.answerDen = '';
                this.etapes = ['', '', '', '', '', ''];
                this.blocked = false;
                if (this.mode !== 'chrono') {
                    this.attemptsLeft = 3;
                }
                if (!this.marathon && this.index + 1 >= this.questions.length) {
                    this.finish();
                } else {
                    this.index++;
                    this.focusInput();
                }
            },

            finish() {
                if (this.finished) return;
                this.finished = true;
                Champs.fin(this.resultClass);
                if (this.timer) clearInterval(this.timer);
                const params = new URLSearchParams({
                    niveau: ${niveau},
                    mode: this.marathon ? 'marathon' : this.mode,
                    seconde: this.mode === 'libre' ? 0 : this.seconde,
                    correct: this.correct
                });
                fetch('/algebre/${operation}/result?' + params.toString(), {method: 'POST'});
            }
        }));
    });
</script>
</@layout.page>

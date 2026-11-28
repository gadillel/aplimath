<#import "layout.ftlh" as layout>
<@layout.page title="${title}" active="algebre">
<div x-data="exerciceDiv(${questionsJson}, '${mode}', ${seconde}, ${marathon?c})">
    <div class="row justify-content-center">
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
                <@layout.aideClavier flechesShow="current.parts.length > 0"/>
            </div>

            <div class="card shadow-sm" x-show="!finished" x-bind:class="wrong ? 'border-danger border-2 shadow-lg' : ''"
                 data-champs x-effect="index; blocked; finished; Champs.premier()">
                <div class="card-body text-center p-5">
                    <div class="mb-4 div-posee" x-bind:class="wrong ? 'shake' : ''">
                        <div class="div-gauche">
                            <div class="div-ligne">
                                <span class="div-dividende" x-text="current.a"></span>
                            </div>
                            <template x-for="(part, i) in current.parts" :key="index + '-' + i">
                                <div>
                                    <div class="div-ligne">
                                        <span class="div-label" x-show="part.k === 'r'">reste</span>
                                        <span class="div-moins" x-show="part.k === 'p'">−</span>
                                        <input type="number" inputmode="numeric" min="0"
                                               class="form-control div-input"
                                               x-model.number="fields[i]"
                                               x-bind:class="{'is-invalid': shown && fields[i] !== null && Number(fields[i]) !== part.v}"
                                               x-bind:style="stepStyle(part, i)"
                                               x-bind:title="part.k === 'p' ? 'produit à soustraire' : part.k === 'd' ? 'reste + chiffre abaissé' : 'reste final'"
                                               placeholder="?" autocomplete="off">
                                    </div>
                                    <div class="div-barre" x-show="part.k === 'p'"
                                         x-bind:style="stepStyle(part, i)"></div>
                                </div>
                            </template>
                        </div>
                        <div class="div-droite">
                            <div class="div-diviseur" x-text="current.b"></div>
                            <div class="div-quotient">
                                <input type="number" inputmode="numeric" min="0"
                                       class="form-control div-input"
                                       x-model.number="answer"
                                       x-bind:class="{'is-invalid': shown && answer !== null && Number(answer) !== current.q}"
                                       x-bind:style="'width: calc(' + digitsWidth(answer, current.n) + 'ch + 16px)'"
                                       placeholder="?" autocomplete="off">
                                <div class="text-muted div-legende">quotient</div>
                            </div>
                        </div>
                    </div>
                    <div class="text-danger fw-bold mb-2" x-show="wrong">Mauvaise réponse, essayez encore !</div>
                    <div class="text-warning fw-bold mb-2" x-show="missing">Complétez toutes les cases avant de valider.</div>
                    <div class="text-muted small mb-2" x-show="mode === 'libre' && attemptsLeft > 0 && !wrong"
                         x-text="'Essais restants : ' + attemptsLeft"></div>
                    <form x-on:submit.prevent="submit()">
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
                            <strong x-text="correct"></strong> bons calculs en 20 secondes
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
    .div-posee {
        display: inline-flex;
        align-items: stretch;
        text-align: left;
        font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
        font-size: 2rem;
        font-weight: bold;
    }
    .div-gauche {
        padding-right: .6rem;
        border-right: 3px solid #212529;
        min-width: 4ch;
    }
    .div-ligne {
        display: flex;
        justify-content: flex-end;
        align-items: center;
        min-height: 1.7em;
        margin-bottom: 4px;
    }
    .div-dividende {
        padding: 0 8px;
        line-height: 1.6em;
    }
    .div-moins, .div-label {
        margin-right: .3rem;
    }
    .div-label {
        font-size: .9rem;
        font-weight: normal;
        color: #6c757d;
    }
    .div-barre {
        border-top: 3px solid #212529;
        margin-left: auto;
        margin-bottom: 4px;
    }
    .div-droite {
        padding-left: .6rem;
        min-width: 4ch;
    }
    .div-diviseur {
        padding: 0 8px;
        line-height: 1.6em;
        min-height: 1.7em;
        border-bottom: 3px solid #212529;
        margin-bottom: 6px;
    }
    .div-legende {
        font-size: .9rem;
        font-weight: normal;
    }
    .div-posee .div-input {
        font-family: inherit;
        font-size: 1em;
        font-weight: bold;
        height: 1.6em;
        padding: 0 6px;
        border-width: 2px;
        text-align: right;
        -moz-appearance: textfield;
        appearance: textfield;
        box-sizing: border-box;
    }
    .div-posee .div-input::-webkit-outer-spin-button,
    .div-posee .div-input::-webkit-inner-spin-button {
        -webkit-appearance: none;
        margin: 0;
    }
    .div-posee .div-input.is-invalid {
        padding-right: 6px;
        background-image: none;
    }
    .div-posee .div-input::placeholder {
        color: #ced4da;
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
    @keyframes shake {
        0%, 100% { transform: translateX(0); }
        25% { transform: translateX(-8px); }
        75% { transform: translateX(8px); }
    }
    .shake {
        animation: shake .25s ease-in-out;
    }
</style>

<script>
    document.addEventListener('alpine:init', () => {
        Alpine.data('exerciceDiv', (questions, mode, seconde, marathon = false) => ({
            questions,
            mode,
            seconde,
            marathon,
            index: 0,
            fields: [],
            answer: '',
            correct: 0,
            elapsed: 0,
            timer: null,
            finished: false,
            wrong: false,
            blocked: false,
            shown: false,
            missing: false,
            attemptsLeft: mode === 'chrono' ? 1 : 3,

            init() {
                this.resetFields();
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

            // Largeur d'une case en chiffres : au moins la largeur prévue, et elle grandit
            // vers la gauche si l'élève tape plus de chiffres, pour qu'il voie tout ce qu'il écrit.
            digitsWidth(value, min) {
                const len = value === null || value === undefined ? 0 : String(value).length;
                return Math.max(min, len);
            },

            stepStyle(part, i) {
                const w = this.digitsWidth(this.fields[i], part.e + 1);
                return 'margin-right:' + part.o + 'ch; width: calc(' + w + 'ch + 16px)';
            },

            resetFields() {
                this.fields = this.current.parts.map(() => '');
                this.answer = '';
                this.shown = false;
            },

            allFilled() {
                return this.fields.every(f => f !== '' && f !== null)
                    && this.answer !== '' && this.answer !== null;
            },

            allCorrect() {
                return this.current.parts.every((part, i) => Number(this.fields[i]) === part.v)
                    && Number(this.answer) === this.current.q;
            },

            submit() {
                if (this.blocked || this.finished) return;
                if (!this.allFilled()) {
                    this.missing = true;
                    setTimeout(() => { this.missing = false; }, 1500);
                    return;
                }
                this.shown = true;
                if (this.allCorrect()) {
                    this.correct++;
                    Champs.bip(true);
                    this.next();
                } else {
                    this.attemptsLeft--;
                    Champs.bip(false);
                    this.wrong = true;
                    this.blocked = true;
                    setTimeout(() => {
                        this.wrong = false;
                        if (this.attemptsLeft <= 0) {
                            this.next();
                        } else {
                            this.blocked = false;
                            this.focusFirstEmpty();
                        }
                    }, 1000);
                }
            },

            focusFirstEmpty() {
                this.$nextTick(() => {
                    const inputs = this.$el.querySelectorAll('.div-input');
                    if (inputs.length === 0) return;
                    const empty = Array.from(inputs).find(el => el.value === '');
                    (empty || inputs[0]).focus();
                });
            },

            next() {
                this.resetFields();
                this.blocked = false;
                if (this.mode !== 'chrono') {
                    this.attemptsLeft = 3;
                }
                if (!this.marathon && this.index + 1 >= this.questions.length) {
                    this.finish();
                } else {
                    this.index++;
                    this.focusFirstEmpty();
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

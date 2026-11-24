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

            <div class="card shadow-sm" x-show="!finished" x-bind:class="wrong ? 'border-danger border-2 shadow-lg' : ''">
                <div class="card-body text-center p-5">
                    <div class="d-inline-block mb-4 op-posee div-posee" x-bind:class="wrong ? 'shake' : ''">
                        <div class="div-dividende">
                            <span class="op-num" x-text="current.a"></span>
                        </div>
                        <div class="div-diviseur">
                            <span class="op-num" x-text="current.b"></span>
                        </div>
                        <div class="div-reste">
                            <template x-if="current.reste">
                                <div class="d-flex align-items-center justify-content-end gap-2">
                                    <span class="text-muted small">reste</span>
                                    <input type="number" inputmode="numeric" min="0"
                                           class="form-control op-input"
                                           x-model.number="reste"
                                           x-bind:class="{'is-invalid': shown && reste !== null && Number(reste) !== current.r}"
                                           placeholder="?" autocomplete="off">
                                </div>
                            </template>
                        </div>
                        <div class="div-quotient">
                            <input type="number" inputmode="numeric" min="0"
                                   class="form-control op-input"
                                   x-model.number="answer"
                                   x-bind:class="{'is-invalid': shown && answer !== null && Number(answer) !== current.q}"
                                   placeholder="?" autocomplete="off">
                            <div class="text-muted small text-start">quotient</div>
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
    .op-posee {
        font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    }
    .div-posee {
        display: grid;
        grid-template-columns: auto auto;
        grid-template-rows: auto auto;
    }
    .div-dividende {
        padding: 0 1rem .5rem 0;
        border-right: 3px solid #212529;
        text-align: right;
    }
    .div-diviseur {
        padding: 0 0 .5rem 1rem;
        border-bottom: 3px solid #212529;
        text-align: left;
    }
    .div-reste {
        padding: .5rem 1rem 0 0;
        border-right: 3px solid #212529;
        min-height: 44px;
    }
    .div-quotient {
        padding: .5rem 0 0 1rem;
    }
    .op-num {
        font-size: 2.2rem;
        font-weight: bold;
        line-height: 1.2;
    }
    .op-input {
        width: 120px;
        height: 44px;
        font-size: 1.6rem;
        font-weight: bold;
        text-align: right;
        font-family: inherit;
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
            reste: '',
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

            resetFields() {
                this.reste = '';
                this.answer = '';
                this.shown = false;
            },

            allFilled() {
                const resteOk = !this.current.reste || (this.reste !== '' && this.reste !== null);
                return resteOk && this.answer !== '' && this.answer !== null;
            },

            allCorrect() {
                const resteOk = !this.current.reste || Number(this.reste) === this.current.r;
                return resteOk && Number(this.answer) === this.current.q;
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
                    this.next();
                } else {
                    this.attemptsLeft--;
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
                    const inputs = this.$el.querySelectorAll('.op-input');
                    if (inputs.length === 0) return;
                    // On commence par le quotient, puis le reste.
                    const ordered = Array.from(inputs).reverse();
                    const empty = ordered.find(el => el.value === '');
                    (empty || ordered[0]).focus();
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

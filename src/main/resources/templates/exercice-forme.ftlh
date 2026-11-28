<#import "layout.ftlh" as layout>
<@layout.page title="${title}" active="geometrie">
<div x-data="exerciceForme(${questionsJson}, '${mode}', ${seconde}, ${marathon?c})">
    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-6">

            <div class="d-flex justify-content-between align-items-center mb-3">
                <span class="badge bg-primary fs-6" x-show="!marathon" x-text="'Question ' + (index + 1) + ' / ' + questions.length"></span>
                <span class="badge bg-primary fs-6" x-show="marathon" x-text="'Forme ' + (index + 1)"></span>
                <#if mode == "chrono">
                <span class="badge fs-6" :class="behind && !marathon ? 'bg-danger' : 'bg-success'">
                    <i class="bi bi-stopwatch me-1"></i><span x-text="remainingText"></span>
                </span>
                </#if>
            </div>

            <div class="text-muted small mb-3">
                <i class="bi bi-bounding-box-circles me-1"></i>
                Formes de cet exercice :
                <#list shapeLabels as s>${s}<#sep> · </#list>
            </div>

            <#if mode == "chrono">
            <div class="progress mb-4" style="height: 12px;">
                <div class="progress-bar" :class="behind && !marathon ? 'bg-danger' : 'bg-success'"
                     x-bind:style="'width:' + progress + '%'"></div>
            </div>
            </#if>

            <div x-show="!finished">
                <@layout.aideClavier choix=true/>
            </div>

            <div class="card shadow-sm" x-show="!finished" x-bind:class="wrong ? 'border-danger border-2 shadow-lg' : ''"
                 data-champs x-effect="index; blocked; finished; Champs.premier()">
                <div class="card-body text-center p-5">
                    <div class="mb-4" x-bind:class="wrong ? 'shake' : ''">
                        <svg width="240" height="240" viewBox="0 0 260 260" class="mx-auto d-block">
                            <g x-bind:transform="'translate(130,130) rotate(' + current.rotation + ')'">
                                <circle r="70" fill="none" stroke="#212529" stroke-width="6" x-show="current.shape === 'cercle'"></circle>
                                <ellipse rx="85" ry="55" fill="none" stroke="#212529" stroke-width="6" x-show="current.shape === 'ovale'"></ellipse>
                                <polygon x-bind:points="current.points" fill="none" stroke="#212529" stroke-width="6" stroke-linejoin="round" x-show="current.shape !== 'cercle' && current.shape !== 'ovale'"></polygon>
                            </g>
                            <text x="130" y="130" text-anchor="middle" dominant-baseline="central" font-size="22" font-weight="bold" fill="#495057"
                                  x-show="current.sides >= 6" x-text="current.sides + ' côtés'"></text>
                        </svg>
                    </div>
                    <div class="text-danger fw-bold mb-2" x-show="wrong">Mauvaise réponse, essayez encore !</div>
                    <div class="text-muted small mb-2" x-show="mode === 'libre' && attemptsLeft > 0 && !wrong"
                         x-text="'Essais restants : ' + attemptsLeft"></div>
                    <div class="d-flex flex-wrap justify-content-center gap-2 mb-4">
                        <template x-for="(choice, i) in current.choices" :key="i">
                            <button type="button" class="btn btn-lg" data-choix
                                    :class="shown && i === current.answer ? 'btn-success' : (shown && i === selected ? 'btn-danger' : 'btn-outline-primary')"
                                    x-on:click="select(i)"
                                    x-bind:disabled="blocked">
                                <i class="bi me-1"
                                   :class="shown && i === current.answer ? 'bi-check-circle-fill' : (shown && i === selected ? 'bi-x-circle-fill' : 'bi-circle')"></i>
                                <span x-text="choice"></span>
                            </button>
                        </template>
                    </div>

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
                    <a href="/geometrie/forme?niveau=${niveau}" class="btn btn-outline-primary">Autres exercices</a>
                </div>
            </div>
        </div>
    </div>
</div>

<style>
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
        Alpine.data('exerciceForme', (questions, mode, seconde, marathon = false) => ({
            questions,
            mode,
            seconde,
            marathon,
            index: 0,
            selected: null,
            correct: 0,
            elapsed: 0,
            timer: null,
            finished: false,
            wrong: false,
            blocked: false,
            shown: false,
            attemptsLeft: mode === 'chrono' ? 1 : 3,

            init() {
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

            select(i) {
                if (this.blocked || this.finished || this.shown) return;
                this.selected = i;
                this.shown = true;
                if (i === this.current.answer) {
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
                            this.shown = false;
                            this.selected = null;
                        }
                    }, 1000);
                }
            },

            next() {
                this.selected = null;
                this.shown = false;
                this.blocked = false;
                if (this.mode !== 'chrono') {
                    this.attemptsLeft = 3;
                }
                if (!this.marathon && this.index + 1 >= this.questions.length) {
                    this.finish();
                } else {
                    this.index++;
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
                fetch('/geometrie/forme/result?' + params.toString(), {method: 'POST'});
            }
        }));
    });
</script>
</@layout.page>

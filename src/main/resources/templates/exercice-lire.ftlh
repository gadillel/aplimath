<#import "layout.ftlh" as layout>
<@layout.page title="${title}" active="heure">
<div x-data="exerciceLire(${questionsJson}, '${mode}', ${seconde}, ${marathon?c}, ${saisie?c}, ${placer?c})">
    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-6">

            <div class="d-flex justify-content-between align-items-center mb-3">
                <span class="badge bg-primary fs-6" x-show="!marathon" x-text="'Question ' + (index + 1) + ' / ' + questions.length"></span>
                <span class="badge bg-primary fs-6" x-show="marathon" x-text="'Heure ' + (index + 1)"></span>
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
                <#if saisie><@layout.aideClavier/><#elseif !placer><@layout.aideClavier choix=true/></#if>
            </div>

            <div class="card shadow-sm" x-show="!finished" x-bind:class="wrong ? 'border-danger border-2 shadow-lg' : ''"
                 data-champs x-effect="index; blocked; finished; Champs.premier()">
                <div class="card-body text-center p-5">
                    <div class="mb-4" x-bind:class="wrong ? 'shake' : ''">
                        <svg width="240" height="240" viewBox="0 0 220 220" class="mx-auto d-block"
                             x-on:pointerdown="startDrag($event)"
                             x-bind:class="placer ? (dragging ? 'clock-drag grabbing' : 'clock-drag') : ''">
                            <circle cx="110" cy="110" r="95" fill="#fff" stroke="#212529" stroke-width="5"></circle>
                            <text x="110" y="38" text-anchor="middle" dominant-baseline="central" font-size="18" font-weight="bold" fill="#212529">12</text>
                            <text x="146" y="47.6" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">1</text>
                            <text x="172.3" y="74" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">2</text>
                            <text x="182" y="110" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">3</text>
                            <text x="172.3" y="146" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">4</text>
                            <text x="146" y="172.4" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">5</text>
                            <text x="110" y="182" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">6</text>
                            <text x="74" y="172.4" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">7</text>
                            <text x="47.7" y="146" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">8</text>
                            <text x="38" y="110" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">9</text>
                            <text x="47.7" y="74" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">10</text>
                            <text x="74" y="47.6" text-anchor="middle" dominant-baseline="central" font-size="16" font-weight="bold" fill="#212529">11</text>
                            <line x1="110" y1="110" x2="110" y2="38" stroke="#0d6efd" stroke-width="5" stroke-linecap="round"
                                  x-bind:stroke-width="dragging && dragHand === 'minute' ? 7 : 5"
                                  x-bind:transform="'rotate(' + minuteAngle + ' 110 110)'"></line>
                            <line x1="110" y1="110" x2="110" y2="62" stroke="#212529" stroke-width="7" stroke-linecap="round"
                                  x-bind:stroke-width="dragging && dragHand === 'hour' ? 9 : 7"
                                  x-bind:transform="'rotate(' + hourAngle + ' 110 110)'"></line>
                            <circle cx="110" cy="110" r="5" fill="#212529"></circle>
                        </svg>
                    </div>
                    <h3 class="h5 mb-3">
                        <span x-show="!placer">Quelle heure est-il ?</span>
                        <span x-show="placer">Placez les aiguilles sur <strong class="text-primary" x-text="targetText"></strong></span>
                    </h3>
                    <p class="text-muted small mb-2" x-show="placer">Faites glisser la petite (près du centre) ou la grande aiguille (vers le bord). La petite remet les minutes à 00.</p>
                    <div class="text-danger fw-bold mb-2" x-show="wrong">Mauvaise réponse, essayez encore !</div>
                    <div class="text-success fw-bold mb-2" x-show="shown && placer && attemptsLeft <= 0">
                        La bonne réponse était <span x-text="targetText"></span>
                    </div>
                    <div class="text-warning fw-bold mb-2" x-show="missing">Complétez les deux champs avant de valider.</div>
                    <div class="text-muted small mb-2" x-show="mode === 'libre' && attemptsLeft > 0 && !wrong"
                         x-text="'Essais restants : ' + attemptsLeft"></div>
                    <#if placer>
                    <form x-on:submit.prevent="place()">
                        <button type="submit" class="btn btn-primary w-100" x-bind:disabled="blocked">Valider</button>
                    </form>
                    <#elseif saisie>
                    <div class="d-flex justify-content-center align-items-end gap-3 mb-4">
                        <div>
                            <label class="form-label small mb-1">Heures</label>
                            <input type="number" inputmode="numeric" min="1" max="12"
                                   class="form-control form-control-lg text-center" style="width: 110px;"
                                   x-model.number="hourInput"
                                   x-bind:class="{'is-invalid': shown && hourInput !== '' && Number(hourInput) !== current.h}"
                                   autocomplete="off">
                        </div>
                        <span class="fs-3 fw-bold text-muted mb-2">h</span>
                        <div>
                            <label class="form-label small mb-1">Minutes</label>
                            <input type="number" inputmode="numeric" min="0" max="59"
                                   class="form-control form-control-lg text-center" style="width: 110px;"
                                   x-model.number="minuteInput"
                                   x-bind:class="{'is-invalid': shown && minuteInput !== '' && Number(minuteInput) !== current.m}"
                                   autocomplete="off">
                        </div>
                    </div>
                    <form x-on:submit.prevent="submit()">
                        <button type="submit" class="btn btn-primary w-100" x-bind:disabled="blocked">Valider</button>
                    </form>
                    <#else>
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
                    </#if>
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
                    <a href="/heure/lire?niveau=${niveau}" class="btn btn-outline-primary">Autres exercices</a>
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
    .clock-drag {
        cursor: grab;
        touch-action: none;
        -webkit-user-select: none;
        user-select: none;
    }
    .clock-drag.grabbing {
        cursor: grabbing;
    }
</style>

<script>
    document.addEventListener('alpine:init', () => {
        Alpine.data('exerciceLire', (questions, mode, seconde, marathon = false, saisie = false, placer = false) => ({
            questions,
            mode,
            seconde,
            marathon,
            saisie,
            placer,
            index: 0,
            selected: null,
            hourInput: '',
            minuteInput: '',
            correct: 0,
            elapsed: 0,
            timer: null,
            finished: false,
            wrong: false,
            blocked: false,
            shown: false,
            missing: false,
            attemptsLeft: mode === 'chrono' ? 1 : 3,
            posTotal: 0,
            dragging: false,
            dragAngle: 0,
            dragRemainder: 0,
            dragHand: null,
            dragEl: null,
            dragMoveListener: null,
            dragEndListener: null,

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

            get posH() {
                return Math.floor(this.posTotal / 60) || 12;
            },

            get posM() {
                return this.posTotal % 60;
            },

            get hourAngle() {
                const h = this.placer ? this.posH : this.current.h;
                const m = this.placer ? this.posM : this.current.m;
                return (h % 12) * 30 + m * 0.5;
            },

            get minuteAngle() {
                return (this.placer ? this.posM : this.current.m) * 6;
            },

            get targetText() {
                return this.current.h + ' h ' + String(this.current.m).padStart(2, '0');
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

            submit() {
                if (this.blocked || this.finished) return;
                if (this.hourInput === '' || this.minuteInput === '') {
                    this.missing = true;
                    setTimeout(() => { this.missing = false; }, 1500);
                    return;
                }
                this.shown = true;
                const good = Number(this.hourInput) === this.current.h
                    && Number(this.minuteInput) === this.current.m;
                if (good) {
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
                            this.hourInput = '';
                            this.minuteInput = '';
                        }
                    }, 1000);
                }
            },

            startDrag(ev) {
                if (!this.placer || this.blocked || this.finished) return;
                if (ev.pointerType === 'mouse' && ev.button !== 0) return;
                ev.preventDefault();
                this.dragging = true;
                this.dragEl = ev.currentTarget;
                this.dragHand = this.pickHand(ev);
                if (this.dragHand === 'hour') {
                    // Moving the hour hand always puts the minute hand on 12.
                    this.posTotal = (this.posH % 12) * 60;
                } else {
                    this.setMinuteFromPointer(ev);
                }
                this.dragAngle = this.angleFrom(ev);
                this.dragRemainder = 0;
                // Window listeners keep the drag alive even if Alpine re-renders
                // the hand under the pointer or the pointer leaves the SVG.
                this.dragMoveListener = ev => this.moveDrag(ev);
                this.dragEndListener = ev => this.endDrag(ev);
                window.addEventListener('pointermove', this.dragMoveListener);
                window.addEventListener('pointerup', this.dragEndListener);
                window.addEventListener('pointercancel', this.dragEndListener);
            },

            moveDrag(ev) {
                if (!this.dragging) return;
                if (this.dragHand === 'minute') {
                    // Let the minute hand follow the pointer directly, in 5-minute steps.
                    this.setMinuteFromPointer(ev);
                    return;
                }
                const a = this.angleFrom(ev);
                let delta = a - this.dragAngle;
                if (delta > 180) delta -= 360;
                if (delta < -180) delta += 360;
                this.dragAngle = a;
                // Keep the sub-step angle so slow mouse movements add up instead of being lost.
                this.dragRemainder += delta;
                // Add a tiny tolerance so exact 30-degree boundaries are not lost
                // to floating-point error during slow drags.
                const steps = Math.trunc((this.dragRemainder + Math.sign(this.dragRemainder) * 1e-6) / 30);
                if (steps !== 0) {
                    this.dragRemainder -= steps * 30;
                    if (Math.abs(this.dragRemainder) < 1e-6) this.dragRemainder = 0;
                    this.adjustHand(steps);
                }
            },

            endDrag(ev) {
                if (!this.dragging) return;
                // The final pointermove can be coalesced with pointerup; apply the
                // release position before ending so the last hand step is not lost.
                if (ev && ev.type === 'pointerup') {
                    this.moveDrag(ev);
                }
                this.dragging = false;
                if (this.dragMoveListener) {
                    window.removeEventListener('pointermove', this.dragMoveListener);
                    this.dragMoveListener = null;
                }
                if (this.dragEndListener) {
                    window.removeEventListener('pointerup', this.dragEndListener);
                    window.removeEventListener('pointercancel', this.dragEndListener);
                    this.dragEndListener = null;
                }
                this.dragEl = null;
                this.dragHand = null;
                this.dragRemainder = 0;
            },

            pickHand(ev) {
                const rect = ev.currentTarget.getBoundingClientRect();
                const cx = rect.left + rect.width / 2;
                const cy = rect.top + rect.height / 2;
                const scale = rect.width / 220;
                const center = {x: cx, y: cy};
                const point = {x: ev.clientX, y: ev.clientY};
                const hourTip = this.handTip(center, this.hourAngle, 48 * scale);
                const minuteTip = this.handTip(center, this.minuteAngle, 72 * scale);
                const hourDist = this.distanceToSegment(point, center, hourTip);
                const minuteDist = this.distanceToSegment(point, center, minuteTip);
                // At 12:00 both hands overlap; the inner part selects the hour hand.
                return hourDist <= minuteDist ? 'hour' : 'minute';
            },

            handTip(center, angle, length) {
                const rad = angle * Math.PI / 180;
                return {
                    x: center.x + length * Math.sin(rad),
                    y: center.y - length * Math.cos(rad)
                };
            },

            distanceToSegment(point, start, end) {
                const dx = end.x - start.x;
                const dy = end.y - start.y;
                const len2 = dx * dx + dy * dy;
                const t = len2 ? Math.max(0, Math.min(1,
                    ((point.x - start.x) * dx + (point.y - start.y) * dy) / len2)) : 0;
                const x = start.x + t * dx;
                const y = start.y + t * dy;
                return Math.hypot(point.x - x, point.y - y);
            },

            angleFrom(ev) {
                const target = this.dragEl || ev.currentTarget;
                const rect = target.getBoundingClientRect();
                const cx = rect.left + rect.width / 2;
                const cy = rect.top + rect.height / 2;
                const deg = Math.atan2(ev.clientY - cy, ev.clientX - cx) * 180 / Math.PI;
                return (deg + 450) % 360;
            },

            setMinuteFromPointer(ev) {
                const angle = this.angleFrom(ev);
                const minute = (Math.round(angle / 30) * 5) % 60;
                const hour = this.posH % 12;
                this.posTotal = (hour * 60 + minute + 720) % 720;
            },

            adjustHand(steps) {
                if (this.blocked || this.finished) return;
                if (this.dragHand === 'hour') {
                    this.posTotal = (this.posTotal + steps * 60 + 720) % 720;
                } else {
                    this.posTotal = (this.posTotal + steps * 5 + 720) % 720;
                }
            },

            place() {
                if (this.blocked || this.finished) return;
                this.shown = true;
                if (this.posH === this.current.h && this.posM === this.current.m) {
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
                        }
                    }, 1200);
                }
            },

            next() {
                this.selected = null;
                this.hourInput = '';
                this.minuteInput = '';
                if (this.placer) {
                    this.posTotal = 0;
                }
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
                fetch('/heure/lire/result?' + params.toString(), {method: 'POST'});
            }
        }));
    });
</script>
</@layout.page>

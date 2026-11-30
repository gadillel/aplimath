<#import "layout.ftlh" as layout>
<@layout.page title="Leçon : les fractions" active="algebre">
<div class="row justify-content-center lecon">
    <div class="col-lg-9">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h1 class="mb-0"><i class="bi bi-book text-info me-2"></i>Leçon : les fractions</h1>
            <a href="/algebre/fraction?niveau=${niveau}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left me-1"></i>Retour aux exercices</a>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Le vocabulaire</h2>
                <div class="d-flex align-items-center gap-4 flex-wrap">
                    <span class="frac fs-1 fw-bold"><span class="c-num">3</span><span class="c-den">4</span></span>
                    <ul class="mb-0">
                        <li>Le nombre du bas est le <strong class="c-den">dénominateur</strong> : il dit <strong>en combien de parts égales</strong> on a partagé l'unité.</li>
                        <li>Le nombre du haut est le <strong class="c-num">numérateur</strong> : il dit <strong>combien de parts</strong> on prend.</li>
                        <li>On lit « trois quarts ». Demi (2), tiers (3), quart (4), puis cinquième, sixième, septième…</li>
                    </ul>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4 ${(niveau == 1)?then('border-primary', '')}">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveau 1 : la tarte</h2>
                <div class="d-flex align-items-center gap-4 flex-wrap">
                    <svg width="140" height="140" viewBox="0 0 200 200" aria-label="Tarte coupée en 4, 3 parts coloriées">
                        <path d="M100,100 L100,10 A90,90 0 0 1 190,100 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/>
                        <path d="M100,100 L190,100 A90,90 0 0 1 100,190 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/>
                        <path d="M100,100 L100,190 A90,90 0 0 1 10,100 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/>
                        <path d="M100,100 L10,100 A90,90 0 0 1 100,10 Z" fill="#fff" stroke="#212529" stroke-width="3"/>
                    </svg>
                    <p class="mb-0">Je compte <strong>toutes les parts</strong> : 4, c'est le <span class="c-den fw-bold">dénominateur</span>.<br>
                    Je compte les <strong>parts coloriées</strong> : 3, c'est le <span class="c-num fw-bold">numérateur</span>.<br>
                    La partie coloriée représente <span class="frac fw-bold"><span>3</span><span>4</span></span> de la tarte.</p>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4 ${(niveau == 2)?then('border-primary', '')}">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveau 2 : écrire toute la fraction</h2>
                <p>C'est la même tarte, mais il faut écrire les <strong>deux</strong> nombres :</p>
                <ol class="mb-0">
                    <li>En <strong>bas</strong>, le <span class="c-den fw-bold">dénominateur</span> : en combien de parts égales la tarte est coupée (2, 3 ou 4).</li>
                    <li>En <strong>haut</strong>, le <span class="c-num fw-bold">numérateur</span> : combien de parts sont coloriées.</li>
                    <li>Une tarte coupée en 3 avec 2 parts coloriées : <span class="frac fw-bold"><span>2</span><span>3</span></span> (deux tiers).</li>
                </ol>
            </div>
        </div>
        <div class="card shadow-sm mb-4 ${(niveau == 3)?then('border-primary', '')}">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveau 3 : additionner des fractions</h2>
                <p>Je veux calculer <span class="frac fw-bold "><span>1</span><span>2</span></span> + <span class="frac fw-bold "><span>1</span><span>3</span></span>. Les parts n'ont <strong>pas la même taille</strong> : une demi-tarte est plus grosse qu'un tiers de tarte.
                Je ne peux donc pas additionner tout de suite.</p>
                <div class="d-flex align-items-center justify-content-center flex-wrap gap-3 mb-3"><figure class="text-center mb-0"><svg width="120" height="120" viewBox="0 0 200 200"><path d="M100,100 L100.0,10.0 A90,90 0 0 1 100.0,190.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/><path d="M100,100 L100.0,190.0 A90,90 0 0 1 100.0,10.0 Z" fill="#ffffff" stroke="#212529" stroke-width="3"/></svg><figcaption class="small text-muted mt-1">1/2 : 1 part sur 2</figcaption></figure><span class="fs-2 fw-bold">+</span><figure class="text-center mb-0"><svg width="120" height="120" viewBox="0 0 200 200"><path d="M100,100 L100.0,10.0 A90,90 0 0 1 177.9,145.0 Z" fill="#0d6efd" stroke="#212529" stroke-width="3"/><path d="M100,100 L177.9,145.0 A90,90 0 0 1 22.1,145.0 Z" fill="#ffffff" stroke="#212529" stroke-width="3"/><path d="M100,100 L22.1,145.0 A90,90 0 0 1 100.0,10.0 Z" fill="#ffffff" stroke="#212529" stroke-width="3"/></svg><figcaption class="small text-muted mt-1">1/3 : 1 part sur 3</figcaption></figure><span class="fs-2 fw-bold">=</span><span class="fs-2 fw-bold">?</span></div>
                <p><strong>L'astuce : je recoupe les parts pour qu'elles aient toutes la même taille.</strong></p>
                <ul>
                    <li>Je coupe chaque <strong>demi</strong> en <strong>3</strong> : la tarte a maintenant 2 × 3 = <span class="c-den fw-bold">6</span> parts, et la moitié en fait 3. Donc <span class="frac fw-bold "><span>1</span><span>2</span></span> = <span class="frac fw-bold "><span>3</span><span>6</span></span>.</li>
                    <li>Je coupe chaque <strong>tiers</strong> en <strong>2</strong> : la tarte a aussi 3 × 2 = <span class="c-den fw-bold">6</span> parts, et le tiers en fait 2. Donc <span class="frac fw-bold "><span>1</span><span>3</span></span> = <span class="frac fw-bold "><span>2</span><span>6</span></span>.</li>
                </ul>
                <div class="d-flex align-items-center justify-content-center flex-wrap gap-3 mb-3"><figure class="text-center mb-0"><svg width="120" height="120" viewBox="0 0 200 200"><path d="M100,100 L100.0,10.0 A90,90 0 0 1 177.9,55.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L177.9,55.0 A90,90 0 0 1 177.9,145.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L177.9,145.0 A90,90 0 0 1 100.0,190.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L100.0,190.0 A90,90 0 0 1 22.1,145.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L22.1,145.0 A90,90 0 0 1 22.1,55.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L22.1,55.0 A90,90 0 0 1 100.0,10.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><line x1="100" y1="100" x2="100.0" y2="10.0" stroke="#212529" stroke-width="4"/><line x1="100" y1="100" x2="100.0" y2="190.0" stroke="#212529" stroke-width="4"/><circle cx="100" cy="100" r="90" fill="none" stroke="#212529" stroke-width="4"/></svg><figcaption class="small text-muted mt-1">1/2 = 3/6</figcaption></figure><span class="fs-2 fw-bold">+</span><figure class="text-center mb-0"><svg width="120" height="120" viewBox="0 0 200 200"><path d="M100,100 L100.0,10.0 A90,90 0 0 1 177.9,55.0 Z" fill="#0d6efd" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L177.9,55.0 A90,90 0 0 1 177.9,145.0 Z" fill="#0d6efd" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L177.9,145.0 A90,90 0 0 1 100.0,190.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L100.0,190.0 A90,90 0 0 1 22.1,145.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L22.1,145.0 A90,90 0 0 1 22.1,55.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><path d="M100,100 L22.1,55.0 A90,90 0 0 1 100.0,10.0 Z" fill="#ffffff" stroke="#212529" stroke-width="1.5" stroke-dasharray="6 4"/><line x1="100" y1="100" x2="100.0" y2="10.0" stroke="#212529" stroke-width="4"/><line x1="100" y1="100" x2="177.9" y2="145.0" stroke="#212529" stroke-width="4"/><line x1="100" y1="100" x2="22.1" y2="145.0" stroke="#212529" stroke-width="4"/><circle cx="100" cy="100" r="90" fill="none" stroke="#212529" stroke-width="4"/></svg><figcaption class="small text-muted mt-1">1/3 = 2/6</figcaption></figure><span class="fs-2 fw-bold">=</span><figure class="text-center mb-0"><svg width="120" height="120" viewBox="0 0 200 200"><path d="M100,100 L100.0,10.0 A90,90 0 0 1 177.9,55.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/><path d="M100,100 L177.9,55.0 A90,90 0 0 1 177.9,145.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/><path d="M100,100 L177.9,145.0 A90,90 0 0 1 100.0,190.0 Z" fill="#fd7e14" stroke="#212529" stroke-width="3"/><path d="M100,100 L100.0,190.0 A90,90 0 0 1 22.1,145.0 Z" fill="#0d6efd" stroke="#212529" stroke-width="3"/><path d="M100,100 L22.1,145.0 A90,90 0 0 1 22.1,55.0 Z" fill="#0d6efd" stroke="#212529" stroke-width="3"/><path d="M100,100 L22.1,55.0 A90,90 0 0 1 100.0,10.0 Z" fill="#ffffff" stroke="#212529" stroke-width="3"/></svg><figcaption class="small text-muted mt-1">5/6</figcaption></figure></div>
                <p>Maintenant toutes les parts sont des <strong>sixièmes</strong>, elles ont la même taille : je peux additionner les numérateurs.</p>
                <p class="fs-4 text-center"><span class="frac fw-bold "><span>1</span><span>2</span></span> + <span class="frac fw-bold "><span>1</span><span>3</span></span> = <span class="frac fw-bold "><span>3</span><span>6</span></span> + <span class="frac fw-bold "><span>2</span><span>6</span></span> = <span class="frac fw-bold c-num"><span>5</span><span>6</span></span></p>
                <div class="alert alert-info mb-3">
                    <strong>La méthode :</strong> je cherche un nombre de parts commun aux deux tartes (pour des demis et des tiers : 6 ; pour des demis et des quarts : 4 ;
                    pour des tiers et des quarts : 12), je transforme chaque fraction, puis j'additionne les numérateurs en gardant le dénominateur.
                </div>
                <div class="alert alert-success mb-0">
                    <strong>Simplifier :</strong> si le résultat peut se réduire, je divise le numérateur et le dénominateur par un même nombre.
                    <span class="frac fw-bold "><span>1</span><span>2</span></span> + <span class="frac fw-bold "><span>1</span><span>4</span></span> = <span class="frac fw-bold "><span>4</span><span>8</span></span> + <span class="frac fw-bold "><span>2</span><span>8</span></span> = <span class="frac fw-bold "><span>6</span><span>8</span></span> = <span class="frac fw-bold c-num"><span>3</span><span>4</span></span> (6 ÷ 2 = 3 et 8 ÷ 2 = 4).
                    Quand le numérateur devient égal au dénominateur, j'écris <strong>1</strong>.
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
        vertical-align: middle;
        line-height: 1.1;
    }
    .frac > span:first-child {
        border-bottom: 3px solid currentColor;
        padding: 0 .2em;
    }
    .c-num { color: #198754; }
    .c-den { color: #d63384; }
</style>
</@layout.page>

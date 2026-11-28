<#import "layout.ftlh" as layout>
<@layout.page title="Leçon : la division" active="algebre">
<div class="row justify-content-center lecon">
    <div class="col-lg-9">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h1 class="mb-0"><i class="bi bi-book text-info me-2"></i>Leçon : la division</h1>
            <a href="/algebre/division?niveau=${niveau}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left me-1"></i>Retour aux exercices</a>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Le vocabulaire</h2>
                <p>Dans la division de <strong>157 par 6</strong> : 157 est le <strong>dividende</strong>, 6 est le <strong>diviseur</strong>,
                26 est le <strong class="c-quot">quotient</strong> et 1 est le <strong class="c-reste">reste</strong>.</p>
                <p class="mb-0">On peut toujours vérifier : <strong>(quotient × diviseur) + reste = dividende</strong>, donc 26 × 6 + 1 = 157.
                Et le reste doit toujours être <strong>plus petit que le diviseur</strong>.</p>
            </div>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveau 1 : les tables à l'envers</h2>
                <p class="mb-0">56 ÷ 7, c'est chercher <strong>combien de fois 7 il y a dans 56</strong>. Je cherche dans la table de 7 : 7 × <strong>8</strong> = 56.
                Donc 56 ÷ 7 = <strong class="c-quot">8</strong>, et le reste vaut 0.</p>
            </div>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveaux 2 et 3 : la division posée</h2>
                <div class="row align-items-start">
                    <div class="col-md-5 text-center mb-3">
        <div class="posee">
            <div class="gauche">
                <div class="ligne"><span class="nb">157</span></div>
                <div class="ligne"><span class="signe">−</span><span class="nb c-prod" style="width: calc(2ch + 12px); margin-right: 1ch; text-align: right">12</span></div>
                <div class="barre" style="width: calc(2ch + 12px); margin-right: 1ch"></div>
                <div class="ligne"><span class="nb c-reste" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">3<span class="c-abaisse">7</span></span></div>
                <div class="ligne"><span class="signe">−</span><span class="nb c-prod" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">36</span></div>
                <div class="barre" style="width: calc(3ch + 12px); margin-right: 0ch"></div>
                <div class="ligne"><span class="lbl">reste</span><span class="nb c-reste" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">1</span></div>
            </div>
            <div class="droite">
                <div class="diviseur">6</div>
                <div class="nb c-quot">26</div>
            </div>
        </div>
                    </div>
                    <div class="col-md-7">
                        <ol>
                            <li>Je prends assez de chiffres pour pouvoir diviser : dans 1, il n'y a pas 6. Je prends donc <strong>15</strong>.</li>
                            <li>Dans 15, combien de fois 6 ? 6 × 2 = 12 et 6 × 3 = 18 (trop grand). Donc <strong class="c-quot">2</strong> fois : j'écris 2 au quotient.</li>
                            <li>J'écris le <span class="c-prod fw-bold">produit</span> 2 × 6 = <strong class="c-prod">12</strong> sous 15 et je soustrais : 15 − 12 = 3.</li>
                            <li>J'<strong>abaisse</strong> le chiffre suivant, le <span class="c-abaisse fw-bold">7</span>, à côté du 3 : j'obtiens <strong class="c-reste">37</strong>.</li>
                            <li>Dans 37, combien de fois 6 ? <strong class="c-quot">6</strong> fois (6 × 6 = <strong class="c-prod">36</strong>). Je soustrais : 37 − 36 = <strong class="c-reste">1</strong>.</li>
                            <li>Il n'y a plus de chiffre à abaisser : <strong class="c-reste">1</strong> est le reste. Le quotient est <strong class="c-quot">26</strong>.</li>
                        </ol>
                    </div>
                </div>
                <div class="alert alert-info mb-0">
                    <strong>Ce qu'il faut écrire dans les cases intermédiaires</strong>, de haut en bas :
                    <ul class="mb-0 mt-2">
                        <li>après le signe <strong>−</strong> : le <span class="c-prod fw-bold">produit</span> (chiffre du quotient × diviseur) ;</li>
                        <li>sous le trait : ce qui reste <strong>suivi du chiffre abaissé</strong> (ici 3 puis 7, donc <span class="c-reste fw-bold">37</span>) ;</li>
                        <li>dans la dernière case : le <span class="c-reste fw-bold">reste</span> final ;</li>
                        <li>à droite, sous le diviseur : le <span class="c-quot fw-bold">quotient</span> en entier.</li>
                    </ul>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4 border-primary">
            <div class="card-body">
                <h2 class="h4 mt-0">Exemple complet : ce que je tape dans chaque case (686 ÷ 4)</h2>
                <div class="row align-items-start">
                    <div class="col-md-5 text-center mb-3">
        <div class="posee">
            <div class="gauche">
                <div class="ligne"><span class="nb">686</span></div>
                <div class="ligne"><span class="badge rounded-pill bg-secondary me-1 num-case">1</span><span class="signe">−</span><span class="nb c-prod" style="width: calc(1ch + 12px); margin-right: 2ch; text-align: right">4</span></div>
                <div class="barre" style="width: calc(1ch + 12px); margin-right: 2ch"></div>
                <div class="ligne"><span class="badge rounded-pill bg-secondary me-1 num-case">2</span><span class="nb c-reste" style="width: calc(2ch + 12px); margin-right: 1ch; text-align: right">2<span class="c-abaisse">8</span></span></div>
                <div class="ligne"><span class="badge rounded-pill bg-secondary me-1 num-case">3</span><span class="signe">−</span><span class="nb c-prod" style="width: calc(2ch + 12px); margin-right: 1ch; text-align: right">28</span></div>
                <div class="barre" style="width: calc(2ch + 12px); margin-right: 1ch"></div>
                <div class="ligne"><span class="badge rounded-pill bg-secondary me-1 num-case">4</span><span class="nb c-reste" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right"><span class="c-abaisse">6</span></span></div>
                <div class="ligne"><span class="badge rounded-pill bg-secondary me-1 num-case">5</span><span class="signe">−</span><span class="nb c-prod" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">4</span></div>
                <div class="barre" style="width: calc(3ch + 12px); margin-right: 0ch"></div>
                <div class="ligne"><span class="badge rounded-pill bg-secondary me-1 num-case">6</span><span class="lbl">reste</span><span class="nb c-reste" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">2</span></div>
            </div>
            <div class="droite">
                <div class="diviseur">4</div>
                <div class="nb c-quot"><span class="badge rounded-pill bg-secondary me-1 num-case">7</span>171</div>
            </div>
        </div>
                    </div>
                    <div class="col-md-7">
                        <table class="table table-sm align-middle">
                            <thead>
                            <tr><th>Case</th><th>Je tape</th><th>Pourquoi</th></tr>
                            </thead>
                            <tbody>
                            <tr><td><span class="badge rounded-pill bg-secondary">1</span></td><td class="fw-bold c-prod">4</td><td>Dans 6, il y a <strong class="c-quot">1</strong> fois 4. Produit : 1 × 4 = 4.</td></tr>
                            <tr><td><span class="badge rounded-pill bg-secondary">2</span></td><td class="fw-bold c-reste">28</td><td>6 − 4 = <strong>2</strong>, puis j'abaisse <strong>un seul</strong> chiffre, le <span class="c-abaisse fw-bold">8</span> : 2 et 8 font 28.</td></tr>
                            <tr><td><span class="badge rounded-pill bg-secondary">3</span></td><td class="fw-bold c-prod">28</td><td>Dans 28, il y a <strong class="c-quot">7</strong> fois 4. Produit : 7 × 4 = 28.</td></tr>
                            <tr><td><span class="badge rounded-pill bg-secondary">4</span></td><td class="fw-bold c-reste">6</td><td>28 − 28 = <strong>0</strong>, puis j'abaisse le <span class="c-abaisse fw-bold">6</span> : 0 et 6 font 6 (on tape juste 6).</td></tr>
                            <tr><td><span class="badge rounded-pill bg-secondary">5</span></td><td class="fw-bold c-prod">4</td><td>Dans 6, il y a <strong class="c-quot">1</strong> fois 4. Produit : 1 × 4 = 4.</td></tr>
                            <tr><td><span class="badge rounded-pill bg-secondary">6</span></td><td class="fw-bold c-reste">2</td><td>6 − 4 = 2. Plus rien à abaisser : c'est le <strong>reste</strong>.</td></tr>
                            <tr><td><span class="badge rounded-pill bg-secondary">7</span></td><td class="fw-bold c-quot">171</td><td>Les chiffres du quotient trouvés à chaque étape : 1, 7, 1.</td></tr>
                            </tbody>
                        </table>
                        <div class="alert alert-warning mb-0">
                            <i class="bi bi-exclamation-triangle me-1"></i>
                            <strong>On n'abaisse qu'un chiffre à la fois.</strong> Dans la case 2, on tape <strong>28</strong> et pas 286 :
                            le 6 sera abaissé plus tard, à la case 4. Chaque case « − » correspond à <strong>un seul chiffre</strong> du quotient.
                            <div class="mt-1">Vérification : 171 × 4 + 2 = 684 + 2 = 686.</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Attention au zéro dans le quotient</h2>
                <div class="row align-items-start">
                    <div class="col-md-5 text-center mb-3">
        <div class="posee">
            <div class="gauche">
                <div class="ligne"><span class="nb">824</span></div>
                <div class="ligne"><span class="signe">−</span><span class="nb c-prod" style="width: calc(1ch + 12px); margin-right: 2ch; text-align: right">8</span></div>
                <div class="barre" style="width: calc(1ch + 12px); margin-right: 2ch"></div>
                <div class="ligne"><span class="nb c-reste" style="width: calc(2ch + 12px); margin-right: 1ch; text-align: right"><span class="c-abaisse">2</span></span></div>
                <div class="ligne"><span class="signe">−</span><span class="nb c-prod" style="width: calc(2ch + 12px); margin-right: 1ch; text-align: right">0</span></div>
                <div class="barre" style="width: calc(2ch + 12px); margin-right: 1ch"></div>
                <div class="ligne"><span class="nb c-reste" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">2<span class="c-abaisse">4</span></span></div>
                <div class="ligne"><span class="signe">−</span><span class="nb c-prod" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">24</span></div>
                <div class="barre" style="width: calc(3ch + 12px); margin-right: 0ch"></div>
                <div class="ligne"><span class="lbl">reste</span><span class="nb c-reste" style="width: calc(3ch + 12px); margin-right: 0ch; text-align: right">0</span></div>
            </div>
            <div class="droite">
                <div class="diviseur">4</div>
                <div class="nb c-quot">206</div>
            </div>
        </div>
                    </div>
                    <div class="col-md-7">
                        <ol>
                            <li>Dans 8, combien de fois 4 ? <strong class="c-quot">2</strong> fois : 8 − <span class="c-prod">8</span> = 0.</li>
                            <li>J'abaisse le 2 : j'obtiens <strong class="c-reste">2</strong> (0 suivi de 2).</li>
                            <li>Dans 2, combien de fois 4 ? <strong>Zéro fois !</strong> J'écris <strong class="c-quot">0</strong> au quotient, le produit vaut <span class="c-prod">0</span> et 2 − 0 = 2.</li>
                            <li>J'abaisse le 4 : <strong class="c-reste">24</strong>. Dans 24, il y a <strong class="c-quot">6</strong> fois 4 : 24 − <span class="c-prod">24</span> = <span class="c-reste">0</span>.</li>
                        </ol>
                        <p class="mb-0">Le quotient est <strong class="c-quot">206</strong> et pas 26 : <strong>chaque chiffre abaissé donne un chiffre au quotient</strong>, même si c'est 0.</p>
                    </div>
                </div>
            </div>
        </div>

        <div class="text-center my-4">
            <a href="/algebre/division/exercice?niveau=${niveau}&mode=libre" class="btn btn-primary btn-lg">
                <i class="bi bi-pencil me-1"></i>Je m'entraîne (niveau ${niveau})
            </a>
        </div>
    </div>
</div>

<style>
    .posee {
        display: inline-flex;
        font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
        font-size: 1.7rem;
        font-weight: bold;
        text-align: left;
    }
    .posee .ligne {
        display: flex;
        justify-content: flex-end;
        align-items: center;
        line-height: 1.5em;
    }
    .posee .nb {
        padding: 0 6px;
        white-space: pre;
    }
    .posee .barre {
        border-top: 3px solid #212529;
        margin: 2px 0 2px auto;
    }
    .posee .signe { margin-right: .3rem; }
    .posee .lbl { font-size: .85rem; font-weight: normal; color: #6c757d; margin-right: .3rem; }
    .posee .gauche { padding-right: .6rem; border-right: 3px solid #212529; }
    .posee .droite { padding-left: .6rem; }
    .posee .diviseur { padding: 0 6px; border-bottom: 3px solid #212529; line-height: 1.5em; margin-bottom: 4px; }
    .c-prod { color: #0d6efd; }
    .c-reste { color: #198754; }
    .c-quot { color: #dc3545; }
    .c-abaisse { text-decoration: underline; }
    .lecon h2 { margin-top: 1.5rem; }
    .posee .num-case { font-family: system-ui, sans-serif; font-size: .7rem; }
    .lecon ol li, .lecon ul li { margin-bottom: .4rem; }
</style>
</@layout.page>

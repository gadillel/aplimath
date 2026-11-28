<#import "layout.ftlh" as layout>
<@layout.page title="Leçon : la multiplication" active="algebre">
<div class="row justify-content-center lecon">
    <div class="col-lg-9">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h1 class="mb-0"><i class="bi bi-book text-info me-2"></i>Leçon : la multiplication</h1>
            <a href="/algebre/multiplication?niveau=${niveau}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left me-1"></i>Retour aux exercices</a>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Le vocabulaire</h2>
                <p>Dans <strong>347 × 6 = 2 082</strong>, les nombres 347 et 6 sont les <strong>facteurs</strong> et 2 082 est le <strong>produit</strong>.</p>
                <h2 class="h4">Niveau 1 : les tables</h2>
                <p>Au niveau 1, on multiplie deux nombres plus petits que 10 : il faut connaître ses <strong>tables de multiplication</strong> par cœur.
                Astuce : on peut échanger les deux facteurs, <strong>7 × 8 = 8 × 7 = 56</strong>.</p>
            </div>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveaux 2 et 3 : la multiplication posée</h2>
                <p>Pour multiplier un grand nombre par un chiffre, on le <strong>découpe</strong> en unités, dizaines, centaines :
                <strong>347 = 300 + 40 + 7</strong>. On multiplie chaque morceau par 6, puis on additionne.</p>
                <div class="row align-items-center">
                    <div class="col-md-5 text-center mb-3">
        <div class="posee"><div>
            <div class="ligne"><span class="nb">347</span></div>
            <div class="ligne"><span class="signe">×</span><span class="nb">6</span></div>
            <div class="barre" style="width:100%"></div>
            <div class="ligne"><span class="lbl">7 × 6 =</span><span class="nb c-prod">42</span></div>
            <div class="ligne"><span class="lbl">40 × 6 =</span><span class="nb c-prod">240</span></div>
            <div class="ligne"><span class="lbl">300 × 6 =</span><span class="nb c-prod">1800</span></div>
            <div class="ligne"><span class="signe text-muted">+</span></div>
            <div class="barre" style="width:100%"></div>
            <div class="ligne"><span class="nb c-quot">2082</span></div>
        </div></div>
                    </div>
                    <div class="col-md-7">
                        <p class="mb-2">Dans les <strong>cases intermédiaires</strong>, on écrit les <span class="c-prod fw-bold">produits partiels</span>, en commençant par les unités :</p>
                        <ol>
                            <li>les unités : <strong>7 × 6 = <span class="c-prod">42</span></strong> ;</li>
                            <li>les dizaines : <strong>40 × 6</strong>. Je calcule 4 × 6 = 24 et j'ajoute un zéro : <strong class="c-prod">240</strong> ;</li>
                            <li>les centaines : <strong>300 × 6</strong>. Je calcule 3 × 6 = 18 et j'ajoute deux zéros : <strong class="c-prod">1 800</strong>.</li>
                        </ol>
                        <p class="mb-0">Dans la dernière case, j'écris la <strong>somme</strong> : 42 + 240 + 1 800 = <strong class="c-quot">2 082</strong>.</p>
                    </div>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Attention au zéro</h2>
                <div class="row align-items-center">
                    <div class="col-md-5 text-center mb-3">
        <div class="posee"><div>
            <div class="ligne"><span class="nb">405</span></div>
            <div class="ligne"><span class="signe">×</span><span class="nb">3</span></div>
            <div class="barre" style="width:100%"></div>
            <div class="ligne"><span class="lbl">5 × 3 =</span><span class="nb c-prod">15</span></div>
            <div class="ligne"><span class="lbl">0 × 3 =</span><span class="nb c-prod">0</span></div>
            <div class="ligne"><span class="lbl">400 × 3 =</span><span class="nb c-prod">1200</span></div>
            <div class="ligne"><span class="signe text-muted">+</span></div>
            <div class="barre" style="width:100%"></div>
            <div class="ligne"><span class="nb c-quot">1215</span></div>
        </div></div>
                    </div>
                    <div class="col-md-7">
                        <p>Dans 405, il n'y a <strong>pas de dizaine</strong> : la case des dizaines vaut <strong>0 × 3 = <span class="c-prod">0</span></strong>. Il faut quand même écrire 0 !</p>
                        <p class="mb-0"><i class="bi bi-lightbulb text-warning me-1"></i><strong>Pour vérifier</strong>, j'arrondis : 405 × 3, c'est environ 400 × 3 = 1 200. Mon résultat 1 215 est proche, c'est bon signe.</p>
                    </div>
                </div>
            </div>
        </div>

        <div class="text-center my-4">
            <a href="/algebre/multiplication/exercice?niveau=${niveau}&mode=libre" class="btn btn-primary btn-lg">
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
    .lecon ol li, .lecon ul li { margin-bottom: .4rem; }
</style>
</@layout.page>

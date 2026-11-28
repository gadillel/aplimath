<#import "layout.ftlh" as layout>
<@layout.page title="Leçon : les conversions" active="physique">
<div class="row justify-content-center lecon">
    <div class="col-lg-10">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h1 class="mb-0"><i class="bi bi-book text-info me-2"></i>Leçon : convertir des mesures</h1>
            <a href="/physique/mesure?niveau=${niveau}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left me-1"></i>Retour aux exercices</a>
        </div>
        <div class="card shadow-sm mb-4 ">
            <div class="card-body">
                <h2 class="h4 mt-0">La règle</h2>
                <p>Dans chaque tableau, <strong>une unité vaut 10 fois l'unité qui est juste à sa droite</strong>.</p>
                <ul>
                    <li><strong>k</strong> (kilo) = 1 000 &nbsp;·&nbsp; <strong>h</strong> (hecto) = 100 &nbsp;·&nbsp; <strong>da</strong> (déca) = 10</li>
                    <li><strong>d</strong> (déci) = un dixième &nbsp;·&nbsp; <strong>c</strong> (centi) = un centième &nbsp;·&nbsp; <strong>m</strong> (milli) = un millième</li>
                </ul>
                <p class="mb-2 fw-bold">Longueurs</p>
                <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">km</th><th class="">hm</th><th class="">dam</th><th class="table-primary">m</th><th class="">dm</th><th class="">cm</th><th class="">mm</th></tr></thead>
                    <tbody></tbody>
                </table></div>
                <p class="mb-2 fw-bold">Masses <span class="fw-normal text-muted small">(1 t = 1 000 kg)</span></p>
                <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">t</th><th class=""></th><th class=""></th><th class="">kg</th><th class="">hg</th><th class="">dag</th><th class="table-primary">g</th><th class="">dg</th><th class="">cg</th><th class="">mg</th></tr></thead>
                    <tbody></tbody>
                </table></div>
                <p class="mb-2 fw-bold">Contenances</p>
                <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">hL</th><th class="">daL</th><th class="table-primary">L</th><th class="">dL</th><th class="">cL</th><th class="">mL</th></tr></thead>
                    <tbody></tbody>
                </table></div>
            </div>
        </div>
        <div class="card shadow-sm mb-4 ">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveaux 1 et 2 : vers une plus petite unité</h2>
                <p>On écrit le nombre dans le tableau : <strong>le chiffre des unités va dans la colonne de l'unité de départ</strong>.
                Puis on complète avec des <strong>zéros</strong> jusqu'à la colonne de l'unité d'arrivée.</p>
                <div class="row g-3">
                    <div class="col-md-6">
                        <p class="mb-1"><strong>5 L en mL</strong> : le 5 va dans la colonne L, puis 0 en dL, cL, mL.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">hL</th><th class="">daL</th><th class="table-primary">L</th><th class="">dL</th><th class="">cL</th><th class="">mL</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5">5<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>5 L = <strong class="text-primary">5 000 mL</strong></p>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-1"><strong>2 hL en L</strong> : le 2 va dans la colonne hL, puis 0 en daL et en L.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">hL</th><th class="">daL</th><th class="table-primary">L</th><th class="">dL</th><th class="">cL</th><th class="">mL</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5">2<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>2 hL = <strong class="text-primary">200 L</strong></p>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-1"><strong>3 km en m</strong> : 3 en km, puis 0 en hm, dam, m.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">km</th><th class="">hm</th><th class="">dam</th><th class="table-primary">m</th><th class="">dm</th><th class="">cm</th><th class="">mm</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5">3<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>3 km = <strong class="text-primary">3 000 m</strong></p>
                    </div>
                    <div class="col-12">
                        <p class="mb-1"><strong>1 t en kg</strong> : 1 tonne = 1 000 kg.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">t</th><th class=""></th><th class=""></th><th class="">kg</th><th class="">hg</th><th class="">dag</th><th class="table-primary">g</th><th class="">dg</th><th class="">cg</th><th class="">mg</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5">1<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>1 t = <strong class="text-primary">1 000 kg</strong></p>
                    </div>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4 ">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveau 2 : vers une plus grande unité</h2>
                <p>On écrit le nombre dans le tableau (le chiffre des unités dans la colonne de départ),
                puis on <strong>lit le nombre jusqu'à la colonne d'arrivée</strong> : les zéros de droite disparaissent.</p>
                <p class="mb-1"><strong>4 000 g en kg</strong> : le dernier 0 va en g. On lit jusqu'à la colonne kg : 4.</p>
                <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">t</th><th class=""></th><th class=""></th><th class="">kg</th><th class="">hg</th><th class="">dag</th><th class="table-primary">g</th><th class="">dg</th><th class="">cg</th><th class="">mg</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5">4<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td></tr></tbody>
                </table></div>
                <p class="mb-0">4 000 g = <strong class="text-primary">4 kg</strong></p>
            </div>
        </div>
        <div class="card shadow-sm mb-4 ">
            <div class="card-body">
                <h2 class="h4 mt-0">Niveau 3 : avec une virgule</h2>
                <p>La <strong class="text-danger">virgule</strong> se place <strong>juste après la colonne de l'unité</strong> dans laquelle on veut le résultat.</p>
                <div class="row g-3">
                    <div class="col-md-6">
                        <p class="mb-1"><strong>250 cL en L</strong> : le 0 des unités va en cL. La virgule se met après la colonne L.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">hL</th><th class="">daL</th><th class="table-primary">L</th><th class="">dL</th><th class="">cL</th><th class="">mL</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5">2<span class="text-danger">,</span></td><td class="fw-bold fs-5">5<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>250 cL = 2,50 L = <strong class="text-primary">2,5 L</strong></p>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-1"><strong>2,5 km en m</strong> : le 2 (unités) va en km, le 5 en hm, puis 0 en dam et m.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">km</th><th class="">hm</th><th class="">dam</th><th class="table-primary">m</th><th class="">dm</th><th class="">cm</th><th class="">mm</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5">2<span class="text-danger"></span></td><td class="fw-bold fs-5">5<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>2,5 km = <strong class="text-primary">2 500 m</strong></p>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-1"><strong>7 mm en m</strong> : 7 en mm, on met des 0 jusqu'à la colonne m, et la virgule après m.</p>
                        <div class="table-responsive"><table class="table table-bordered text-center conv mb-2">
                    <thead><tr><th class="">km</th><th class="">hm</th><th class="">dam</th><th class="table-primary">m</th><th class="">dm</th><th class="">cm</th><th class="">mm</th></tr></thead>
                    <tbody><tr><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5"><span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger">,</span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">0<span class="text-danger"></span></td><td class="fw-bold fs-5">7<span class="text-danger"></span></td></tr></tbody>
                </table></div>
                        <p>7 mm = <strong class="text-primary">0,007 m</strong></p>
                    </div>
                </div>
                <div class="alert alert-info mb-0">
                    <i class="bi bi-lightbulb me-1"></i>Astuce pour vérifier : vers une <strong>plus petite</strong> unité, le nombre devient <strong>plus grand</strong> ;
                    vers une <strong>plus grande</strong> unité, il devient <strong>plus petit</strong>.
                </div>
            </div>
        </div>

        <div class="text-center my-4">
            <a href="/physique/mesure/exercice?niveau=${niveau}&mode=libre" class="btn btn-primary btn-lg">
                <i class="bi bi-pencil me-1"></i>Je m'entraîne (niveau ${niveau})
            </a>
        </div>
    </div>
</div>

<style>
    .conv th, .conv td { width: 3.2rem; min-width: 2.6rem; }
    .conv td { height: 2.6rem; }
    .lecon h2 { margin-top: 1.5rem; }
</style>
</@layout.page>

<#import "layout.ftlh" as layout>
<@layout.page title="Leçon : reconnaître les formes" active="geometrie">
<div class="row justify-content-center lecon">
    <div class="col-lg-10">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h1 class="mb-0"><i class="bi bi-book text-info me-2"></i>Leçon : reconnaître les formes</h1>
            <a href="/geometrie/forme?niveau=${niveau}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left me-1"></i>Retour aux exercices</a>
        </div>

        <#if niveau == 1>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Les formes du niveau 1</h2>
                <p>Voici les formes utilisées dans les exercices du niveau 1, avec leur nom.</p>
                <div class="row g-3">
                    <#list formeN1Shapes as f>
                    <div class="col-6 col-md-4 col-lg-3">
                        <div class="card h-100 text-center shape-card">
                            <div class="card-body d-flex flex-column align-items-center justify-content-center">
                                <svg width="110" height="110" viewBox="0 0 260 260" class="mx-auto">
                                    <g transform="translate(130,130)">
                                        <#if f.points == "">
                                        <circle r="70" fill="none" stroke="#212529" stroke-width="6"></circle>
                                        <#else>
                                        <polygon points="${f.points}" fill="none" stroke="#212529" stroke-width="6" stroke-linejoin="round"></polygon>
                                        </#if>
                                    </g>
                                </svg>
                                <h3 class="h6 mt-2 mb-0">${f.label}</h3>
                            </div>
                        </div>
                    </div>
                    </#list>
                </div>
            </div>
        </div>
        <#else>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Toutes les formes du niveau 2</h2>
                <p>Voici <strong>toutes</strong> les formes utilisées dans les exercices du niveau 2.
                En cas de doute pendant un exercice, reviens ici pour les revoir.</p>
                <div class="row g-3">
                    <#list formeN2Shapes as f>
                    <div class="col-6 col-md-4 col-lg-3">
                        <div class="card h-100 text-center shape-card">
                            <div class="card-body d-flex flex-column align-items-center justify-content-center">
                                <svg width="110" height="110" viewBox="0 0 260 260" class="mx-auto">
                                    <g transform="translate(130,130)">
                                        <#if f.points == "">
                                            <#if f.key == "ovale">
                                            <ellipse rx="85" ry="55" fill="none" stroke="#212529" stroke-width="6"></ellipse>
                                            <#else>
                                            <circle r="70" fill="none" stroke="#212529" stroke-width="6"></circle>
                                            </#if>
                                        <#else>
                                        <polygon points="${f.points}" fill="none" stroke="#212529" stroke-width="6" stroke-linejoin="round"></polygon>
                                        </#if>
                                    </g>
                                </svg>
                                <h3 class="h6 mt-2 mb-0">${f.label}</h3>
                            </div>
                        </div>
                    </div>
                    </#list>
                </div>
            </div>
        </div>
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <h2 class="h4 mt-0">Pour ne pas les confondre</h2>
                <div class="row g-3">
                    <div class="col-md-6">
                        <p class="mb-1 fw-bold"><i class="bi bi-triangle me-1 text-primary"></i>Les triangles</p>
                        <ul class="mb-0">
                            <li><strong>Triangle rectangle</strong> : un angle droit.</li>
                            <li><strong>Triangle isocèle</strong> : deux côtés égaux.</li>
                            <li><strong>Triangle équilatéral</strong> : trois côtés égaux.</li>
                        </ul>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-1 fw-bold"><i class="bi bi-bounding-box me-1 text-success"></i>Les quadrilatères</p>
                        <ul class="mb-0">
                            <li><strong>Losange</strong> : 4 côtés égaux, pas d'angle droit.</li>
                            <li><strong>Parallélogramme</strong> : côtés opposés parallèles et égaux.</li>
                            <li><strong>Trapèze</strong> : deux côtés parallèles seulement.</li>
                        </ul>
                    </div>
                    <div class="col-12">
                        <p class="mb-1 fw-bold"><i class="bi bi-hexagon me-1 text-warning"></i>Les polygones : le nombre de côtés</p>
                        <p class="mb-0">Pentagone = 5 côtés · hexagone = 6 · heptagone = 7 · octogone = 8 ·
                        ennéagone = 9 · décagone = 10 · hendécagone = 11 · dodécagone = 12.
                        Le <strong>cercle</strong> et l'<strong>ovale</strong> n'ont pas de côté : leur contour est arrondi.</p>
                    </div>
                </div>
            </div>
        </div>
        </#if>

        <div class="text-center my-4">
            <a href="/geometrie/forme/exercice?niveau=${niveau}&mode=libre" class="btn btn-primary btn-lg">
                <i class="bi bi-pencil me-1"></i>Je m'entraîne (niveau ${niveau})
            </a>
        </div>
    </div>
</div>

<style>
    .shape-card {
        transition: transform .15s, box-shadow .15s;
    }
    .shape-card:hover {
        transform: translateY(-4px);
        box-shadow: 0 .5rem 1rem rgba(0, 0, 0, .15) !important;
    }
    .lecon h2 { margin-top: 1.5rem; }
</style>
</@layout.page>

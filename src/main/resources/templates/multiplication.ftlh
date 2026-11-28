<#import "layout.ftlh" as layout>
<@layout.page title="Multiplication" active="algebre">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Exercices de multiplication</h1>
        <p class="text-muted mb-0">Choisissez un niveau puis un exercice.</p>
    </div>
</div>

<#if lastResult??>
<div class="alert alert-success d-flex align-items-center mb-4">
    <i class="bi bi-trophy me-2 fs-4"></i>
    <div>
        <strong>Score 20 secondes : ${lastResult.score} bons calculs</strong><br>
        <span>Position <strong>${lastResult.rank}</strong> dans le classement du niveau ${lastResult.niveau}.</span>
    </div>
</div>
</#if>

<div x-data="{ niveau: ${selectedNiveau} }">
    <#if userLogin?? && userLogin == "admin">
    <div class="card shadow-sm mb-4 border-danger" x-data="{ open: false }">
        <div class="card-body p-3">
            <button type="button" class="btn btn-link p-0 text-danger d-flex align-items-center gap-2 text-decoration-none"
                    x-on:click="open = !open" :aria-expanded="open" title="Debug : choisir les nombres à multiplier">
                <i class="bi bi-bug fs-4"></i>
                <span x-show="open" x-cloak class="h5 mb-0">Debug : choisir les nombres à multiplier</span>
            </button>
            <div x-show="open" x-cloak>
                <form class="row g-2 align-items-end mt-2" method="get" action="/algebre/multiplication/exercice">
                    <input type="hidden" name="niveau" value="2">
                    <input type="hidden" name="mode" value="libre">
                    <div class="col-auto">
                        <label class="form-label small mb-1" for="debugA">a</label>
                        <input type="number" id="debugA" name="a" value="50" min="1" class="form-control" style="width: 110px;" required>
                    </div>
                    <div class="col-auto fs-4 text-muted" style="padding-bottom: .5rem;">×</div>
                    <div class="col-auto">
                        <label class="form-label small mb-1" for="debugB">b</label>
                        <input type="number" id="debugB" name="b" value="6" min="1" class="form-control" style="width: 110px;" required>
                    </div>
                    <div class="col-auto">
                        <button type="submit" class="btn btn-danger">Lancer l'exercice</button>
                    </div>
                </form>
                <p class="text-muted small mt-2 mb-0">Génère 10 multiplications identiques (a × b) avec la technique posée.</p>
            </div>
        </div>
    </div>
    </#if>
    <div class="mb-4">
        <label class="form-label fw-bold">Niveau</label>
        <div class="d-flex flex-wrap gap-2">
            <a href="/algebre/multiplication?niveau=1" class="btn" :class="niveau === 1 ? 'btn-primary' : 'btn-outline-primary'">Niveau 1 · a × b</a>
            <a href="/algebre/multiplication?niveau=2" class="btn" :class="niveau === 2 ? 'btn-primary' : 'btn-outline-primary'">Niveau 2 · ab × c</a>
            <a href="/algebre/multiplication?niveau=3" class="btn" :class="niveau === 3 ? 'btn-primary' : 'btn-outline-primary'">Niveau 3 · abc × d</a>
        </div>
    </div>

    <#list 1..3 as n>
    <div class="row g-4" x-show="niveau === ${n}" x-cloak>
        <div class="col-6 col-md-4 col-lg-3">
            <a href="/algebre/multiplication/lecon?niveau=${n}" class="text-decoration-none">
                <div class="card shadow-sm text-center h-100 exercise-card border-info">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon bg-info bg-opacity-10 text-info">
                            <i class="bi bi-book"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">Leçon</h2>
                        <p class="text-muted small mb-0">comment poser la multiplication</p>
                    </div>
                </div>
            </a>
        </div>
        <div class="col-6 col-md-4 col-lg-3">
            <a href="/algebre/multiplication/exercice?niveau=${n}&mode=libre" class="text-decoration-none">
                <div class="card shadow-sm text-center h-100 exercise-card">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon bg-secondary bg-opacity-10 text-secondary">
                            <i class="bi bi-hourglass"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">10 multiplications</h2>
                        <p class="text-muted small mb-0">non chronométré</p>
                    </div>
                    <#assign r = results["${n}-libre-0"]!-1>
                    <#if r gte 0>
                    <div class="result-check ${(r < 7)?then('bg-danger', (r == 10)?then('bg-success', 'bg-warning'))}">
                        <i class="bi bi-check-lg"></i>
                    </div>
                    </#if>
                </div>
            </a>
        </div>
        <#list chronos["${n}"] as c>
        <#assign colors = ["bg-success bg-opacity-10 text-success", "bg-warning bg-opacity-10 text-warning", "bg-danger bg-opacity-10 text-danger"]>
        <div class="col-6 col-md-4 col-lg-3" x-data="{ edit: false }">
            <div x-show="!edit">
                <a href="/algebre/multiplication/exercice?niveau=${n}&mode=chrono&seconde=${c.duree}" class="text-decoration-none">
                    <div class="card shadow-sm text-center h-100 exercise-card">
                        <div class="card-body d-flex flex-column align-items-center justify-content-center">
                            <div class="exercise-icon ${colors[c_index]}">
                                <i class="bi bi-stopwatch"></i>
                            </div>
                            <h2 class="h6 mt-3 mb-1">10 multiplications</h2>
                            <p class="text-muted small mb-0">
                                <span>${c.duree}s par multiplication</span>
                                <#if userLogin?? && userLogin == "admin">
                                <button type="button" class="btn btn-link btn-sm p-0 ms-1 align-baseline"
                                        x-on:click="edit = true" title="Modifier la durée">
                                    <i class="bi bi-pencil"></i>
                                </button>
                                </#if>
                            </p>
                        </div>
                        <#assign r = results["${n}-chrono-${c.duree}"]!-1>
                        <#if r gte 0>
                        <div class="result-check ${(r < 7)?then('bg-danger', (r == 10)?then('bg-success', 'bg-warning'))}">
                            <i class="bi bi-check-lg"></i>
                        </div>
                        </#if>
                    </div>
                </a>
            </div>
            <#if userLogin?? && userLogin == "admin">
            <div x-show="edit" x-cloak>
                <div class="card shadow-sm h-100 exercise-card border-warning">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon ${colors[c_index]}">
                            <i class="bi bi-stopwatch"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">10 multiplications</h2>
                        <form method="post" action="/algebre/multiplication/chrono/${c.id}" class="d-flex align-items-center gap-2 mt-1">
                            <input type="hidden" name="niveau" value="${n}">
                            <input type="number" name="duree" value="${c.duree}" min="1" max="120" class="form-control form-control-sm" style="width: 80px;" required>
                            <button type="submit" class="btn btn-success btn-sm" title="Enregistrer"><i class="bi bi-check-lg"></i></button>
                            <button type="button" class="btn btn-outline-secondary btn-sm" x-on:click="edit = false" title="Annuler"><i class="bi bi-x-lg"></i></button>
                        </form>
                    </div>
                </div>
            </div>
            </#if>
        </div>
        </#list>
        <div class="col-6 col-md-4 col-lg-3">
            <a href="/algebre/multiplication/exercice?niveau=${n}&mode=marathon" class="text-decoration-none">
                <div class="card shadow-sm text-center h-100 exercise-card">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon bg-danger bg-opacity-10 text-danger">
                            <i class="bi bi-lightning-charge"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">20 secondes</h2>
                        <p class="text-muted small mb-0">le max de calculs</p>
                    </div>
                    <#assign r = results["${n}-marathon-20"]!-1>
                    <#if r gte 0>
                    <div class="result-check bg-primary">
                        <i class="bi bi-trophy"></i>
                    </div>
                    </#if>
                </div>
            </a>
        </div>
        <div class="col-12">
            <#assign lb = leaderboards["${n}"]>
            <div class="card shadow-sm">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h3 class="h5 mb-0"><i class="bi bi-trophy me-2"></i>Classement 20 secondes</h3>
                        <#if lb.userPos gt 0>
                        <span class="badge bg-primary fs-6">Votre position : ${lb.userPos}<#if lb.userPos == 1>er</#if></span>
                        </#if>
                    </div>
                    <#if lb.top?size gt 0>
                    <div class="table-responsive">
                        <table class="table table-sm align-middle mb-0">
                            <thead>
                            <tr>
                                <th class="w-auto">#</th>
                                <th>Joueur</th>
                                <th class="text-end">Score</th>
                                <th class="text-end">Date</th>
                            </tr>
                            </thead>
                            <tbody>
                            <#list lb.top as row>
                            <tr class="${(row.login == userLogin)?then('table-primary', '')}">
                                <td>${row.rank}</td>
                                <td>${row.login}</td>
                                <td class="text-end"><strong>${row.score}</strong></td>
                                <td class="text-end text-muted small">${row.date}</td>
                            </tr>
                            </#list>
                            </tbody>
                        </table>
                    </div>
                    <#else>
                    <p class="text-muted mb-0">Aucun score pour le moment. Lancez-vous !</p>
                    </#if>
                </div>
            </div>
        </div>
    </div>
    </#list>
</div>

<style>
    .exercise-card {
        cursor: pointer;
        transition: transform .15s, box-shadow .15s;
    }
    .exercise-card:hover {
        transform: translateY(-4px);
        box-shadow: 0 .5rem 1rem rgba(0, 0, 0, .15) !important;
    }
    .exercise-icon {
        width: 72px;
        height: 72px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1.8rem;
    }
    .result-check {
        position: absolute;
        top: 8px;
        right: 8px;
        width: 28px;
        height: 28px;
        border-radius: 50%;
        color: #fff;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1.1rem;
        box-shadow: 0 2px 4px rgba(0, 0, 0, .2);
    }
    .exercise-card {
        position: relative;
    }
    [x-cloak] { display: none !important; }
</style>
</@layout.page>

<#import "layout.ftlh" as layout>
<@layout.page title="Reconnaître les formes" active="geometrie">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Reconnaître les formes</h1>
        <p class="text-muted mb-0">Choisissez un niveau puis un exercice.</p>
    </div>
</div>

<#if lastResult??>
<div class="alert alert-success d-flex align-items-center mb-4">
    <i class="bi bi-trophy me-2 fs-4"></i>
    <div>
        <strong>Score 20 secondes : ${lastResult.score} bonnes réponses</strong><br>
        <span>Position <strong>${lastResult.rank}</strong> dans le classement du niveau ${lastResult.niveau}.</span>
    </div>
</div>
</#if>

<div x-data="{ niveau: ${selectedNiveau} }">
    <div class="mb-4">
        <label class="form-label fw-bold">Niveau</label>
        <div class="d-flex flex-wrap gap-2">
            <a href="/geometrie/forme?niveau=1" class="btn" :class="niveau === 1 ? 'btn-primary' : 'btn-outline-primary'">Niveau 1 · formes simples</a>
            <a href="/geometrie/forme?niveau=2" class="btn" :class="niveau === 2 ? 'btn-primary' : 'btn-outline-primary'">Niveau 2 · formes avancées</a>
            <a href="/geometrie/forme?niveau=3" class="btn" :class="niveau === 3 ? 'btn-primary' : 'btn-outline-primary'">Niveau 3 · bientôt</a>
        </div>
    </div>

    <div class="text-muted small mb-3" x-show="niveau === 1 || niveau === 2" x-cloak>
        <i class="bi bi-bounding-box-circles me-1"></i>
        Formes de cet exercice :
        <span x-show="niveau === 1"><#list formeN1Labels as s>${s}<#sep> · </#list></span>
        <span x-show="niveau === 2"><#list formeN2Labels as s>${s}<#sep> · </#list></span>
    </div>

    <div class="row g-4" x-show="niveau === 1 || niveau === 2" x-cloak>
        <div class="col-6 col-md-4 col-lg-3">
            <a href="/geometrie/forme/exercice?niveau=${selectedNiveau}&mode=libre" class="text-decoration-none">
                <div class="card shadow-sm text-center h-100 exercise-card">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon bg-secondary bg-opacity-10 text-secondary">
                            <i class="bi bi-hourglass"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">10 formes</h2>
                        <p class="text-muted small mb-0">non chronométré</p>
                    </div>
                    <#assign r = results["${selectedNiveau}-libre-0"]!-1>
                    <#if r gte 0>
                    <div class="result-check ${(r < 7)?then('bg-danger', (r == 10)?then('bg-success', 'bg-warning'))}">
                        <i class="bi bi-check-lg"></i>
                    </div>
                    </#if>
                </div>
            </a>
        </div>
        <#list chronos["${selectedNiveau}"] as c>
        <#assign colors = ["bg-success bg-opacity-10 text-success", "bg-warning bg-opacity-10 text-warning", "bg-danger bg-opacity-10 text-danger"]>
        <div class="col-6 col-md-4 col-lg-3">
            <a href="/geometrie/forme/exercice?niveau=${selectedNiveau}&mode=chrono&seconde=${c.duree}" class="text-decoration-none">
                <div class="card shadow-sm text-center h-100 exercise-card">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon ${colors[c_index]}">
                            <i class="bi bi-stopwatch"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">10 formes</h2>
                        <p class="text-muted small mb-0">${c.duree}s par forme</p>
                    </div>
                    <#assign r = results["${selectedNiveau}-chrono-${c.duree}"]!-1>
                    <#if r gte 0>
                    <div class="result-check ${(r < 7)?then('bg-danger', (r == 10)?then('bg-success', 'bg-warning'))}">
                        <i class="bi bi-check-lg"></i>
                    </div>
                    </#if>
                </div>
            </a>
        </div>
        </#list>
        <div class="col-6 col-md-4 col-lg-3">
            <a href="/geometrie/forme/exercice?niveau=${selectedNiveau}&mode=marathon" class="text-decoration-none">
                <div class="card shadow-sm text-center h-100 exercise-card">
                    <div class="card-body d-flex flex-column align-items-center justify-content-center">
                        <div class="exercise-icon bg-danger bg-opacity-10 text-danger">
                            <i class="bi bi-lightning-charge"></i>
                        </div>
                        <h2 class="h6 mt-3 mb-1">20 secondes</h2>
                        <p class="text-muted small mb-0">le max de formes</p>
                    </div>
                    <#assign r = results["${selectedNiveau}-marathon-20"]!-1>
                    <#if r gte 0>
                    <div class="result-check bg-primary">
                        <i class="bi bi-trophy"></i>
                    </div>
                    </#if>
                </div>
            </a>
        </div>
        <div class="col-12">
            <#assign lb = leaderboards["${selectedNiveau}"]>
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

    <div class="row g-4" x-show="niveau === 3" x-cloak>
        <div class="col-12">
            <div class="card shadow-sm">
                <div class="card-body text-center p-5">
                    <div class="exercise-icon bg-secondary bg-opacity-10 text-secondary mx-auto mb-3">
                        <i class="bi bi-tools"></i>
                    </div>
                    <h3 class="h5 mb-2">Bientôt disponible</h3>
                    <p class="text-muted mb-0">Ce niveau est en cours de préparation.</p>
                </div>
            </div>
        </div>
    </div>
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

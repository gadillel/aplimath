<#import "layout.ftlh" as layout>
<@layout.page title="Accueil" active="home">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Mes statistiques</h1>
        <p class="text-muted mb-0">Progression de <strong>${userLogin}</strong> dans Aplimath.</p>
    </div>
</div>

<div class="row g-4 mb-4">
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm h-100">
            <div class="card-body text-center">
                <div class="h2 mb-0">${totalExercices}</div>
                <div class="text-muted small">exercices pratiqués</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm h-100">
            <div class="card-body text-center">
                <div class="h2 mb-0">${totalAttempts}</div>
                <div class="text-muted small">tentatives</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm h-100">
            <div class="card-body text-center">
                <div class="h2 mb-0"><#if hasNotes>${bestScore}<span class="fs-6 text-muted">/10</span><#else>–</#if></div>
                <div class="text-muted small">meilleure note (libre et chrono)</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm h-100">
            <div class="card-body text-center">
                <div class="h2 mb-0"><#if hasNotes>${averageScore}<span class="fs-6 text-muted">/10</span><#else>–</#if></div>
                <div class="text-muted small">note moyenne (libre et chrono)</div>
            </div>
        </div>
    </div>
</div>

<#if hasMarathon>
<p class="text-muted small mb-1">Record marathon : <strong>${bestMarathon}</strong> bonne<#if bestMarathon gt 1>s</#if> réponse<#if bestMarathon gt 1>s</#if> en 20 secondes.</p>
</#if>
<#if lastActivity??>
<p class="text-muted small">Dernière activité : ${lastActivity}</p>
</#if>

<div class="card shadow-sm">
    <div class="card-header bg-white fw-bold">Détail par exercice</div>
    <div class="table-responsive">
        <table class="table table-hover mb-0">
            <thead>
            <tr>
                <th>Menu</th>
                <th>Exercice</th>
                <th>Niveau</th>
                <th>Mode</th>
                <th class="text-center">Meilleur</th>
                <th class="text-center">Moyenne</th>
                <th class="text-center">Tentatives</th>
                <th>Dernière fois</th>
            </tr>
            </thead>
            <tbody>
            <#list exercicesStats as stat>
            <tr>
                <td>${stat.menue}</td>
                <td>${stat.niveau1}</td>
                <td>${stat.niveau2}</td>
                <td>${stat.niveau3}</td>
                <td class="text-center">
                    <#if stat.marathon>
                    <span class="badge bg-info text-dark">${stat.best} bonne<#if stat.best gt 1>s</#if> rép.</span>
                    <#else>
                    <span class="badge ${(stat.best < 7)?then('bg-danger', (stat.best == 10)?then('bg-success', 'bg-warning'))}">
                        ${stat.best}/10
                    </span>
                    </#if>
                </td>
                <td class="text-center"><#if stat.marathon>${stat.average} rép.<#else>${stat.average}/10</#if></td>
                <td class="text-center">${stat.attempts}</td>
                <td class="text-nowrap">${stat.derniereFois}</td>
            </tr>
            <#else>
            <tr>
                <td colspan="8" class="text-center text-muted py-4">
                    Aucun exercice réalisé pour le moment.
                </td>
            </tr>
            </#list>
            </tbody>
        </table>
    </div>
</div>

<#if historique?has_content>
<div class="card shadow-sm mt-4">
    <div class="card-header bg-white fw-bold">Historique <span class="text-muted fw-normal small">(${historique?size} exercice<#if historique?size gt 1>s</#if> faits, du plus récent au plus ancien)</span></div>
    <div class="table-responsive" style="max-height: 480px; overflow-y: auto;">
        <table class="table table-sm table-hover mb-0">
            <thead class="table-light" style="position: sticky; top: 0;">
            <tr>
                <th>Date</th>
                <th>Heure</th>
                <th>Menu</th>
                <th>Exercice</th>
                <th>Niveau</th>
                <th>Mode</th>
                <th class="text-center">Résultat</th>
            </tr>
            </thead>
            <tbody>
            <#list historique as h>
            <tr>
                <td class="text-nowrap">${h.jour}</td>
                <td>${h.heure}</td>
                <td>${h.menue}</td>
                <td>${h.niveau1}</td>
                <td>${h.niveau2}</td>
                <td>${h.niveau3}</td>
                <td class="text-center">
                    <#if h.marathon>
                    <span class="badge bg-info text-dark">${h.score} bonne<#if h.score gt 1>s</#if> rép.</span>
                    <#else>
                    <span class="badge ${(h.score < 7)?then('bg-danger', (h.score == 10)?then('bg-success', 'bg-warning'))}">${h.score}/10</span>
                    </#if>
                </td>
            </tr>
            </#list>
            </tbody>
        </table>
    </div>
</div>
</#if>
</@layout.page>

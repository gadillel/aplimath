<#import "layout.ftlh" as layout>
<@layout.page title="BD" active="bd">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Base de données</h1>
        <p class="text-muted mb-0">Parcourez le contenu de la base.</p>
    </div>
</div>

<div x-data="{ tab: 'topics' }">
    <ul class="nav nav-tabs mb-3">
        <li class="nav-item">
            <button class="nav-link" :class="tab === 'topics' ? 'active' : ''" x-on:click="tab = 'topics'">
                Topics (${topics?size})
            </button>
        </li>
        <li class="nav-item">
            <button class="nav-link" :class="tab === 'exercices' ? 'active' : ''" x-on:click="tab = 'exercices'">
                Exercices (${exercices?size})
            </button>
        </li>
        <li class="nav-item">
            <button class="nav-link" :class="tab === 'scores' ? 'active' : ''" x-on:click="tab = 'scores'">
                Scores (${scores?size})
            </button>
        </li>
        <li class="nav-item">
            <button class="nav-link" :class="tab === 'users' ? 'active' : ''" x-on:click="tab = 'users'">
                Utilisateurs (${users?size})
            </button>
        </li>
    </ul>

    <div x-show="tab === 'topics'" x-cloak>
        <div class="card shadow-sm">
            <div class="card-body">
                <#if topics?size gt 0>
                <table class="table table-sm align-middle mb-0">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Titre</th>
                        <th>Description</th>
                    </tr>
                    </thead>
                    <tbody>
                    <#list topics as t>
                    <tr>
                        <td>${t.id}</td>
                        <td><strong>${t.title}</strong></td>
                        <td>${t.description!''}</td>
                    </tr>
                    </#list>
                    </tbody>
                </table>
                <#else>
                <p class="text-muted mb-0">Aucun topic.</p>
                </#if>
            </div>
        </div>
    </div>

    <div x-show="tab === 'exercices'" x-cloak>
        <div class="card shadow-sm">
            <div class="card-body">
                <#if exercices?size gt 0>
                <table class="table table-sm align-middle mb-0">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Menu</th>
                        <th>Niveau</th>
                        <th>Type</th>
                        <th>Variante</th>
                        <th class="text-end">Durée (s)</th>
                    </tr>
                    </thead>
                    <tbody>
                    <#list exercices as e>
                    <tr>
                        <td>${e.id}</td>
                        <td>${e.menue}</td>
                        <td>${e.niveau2}</td>
                        <td>${e.niveau1}</td>
                        <td>${e.niveau3}</td>
                        <td class="text-end"><strong>${e.duree!'0'}</strong></td>
                    </tr>
                    </#list>
                    </tbody>
                </table>
                <#else>
                <p class="text-muted mb-0">Aucun exercice.</p>
                </#if>
            </div>
        </div>
    </div>

    <div x-show="tab === 'scores'" x-cloak>
        <div class="card shadow-sm">
            <div class="card-body">
                <#if scores?size gt 0>
                <table class="table table-sm align-middle mb-0">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Login</th>
                        <th>Exercice</th>
                        <th class="text-end">Score</th>
                        <th class="text-end">Date</th>
                    </tr>
                    </thead>
                    <tbody>
                    <#list scores as s>
                    <tr>
                        <td>${s.id}</td>
                        <td>${s.login}</td>
                        <td>${s.exercice}</td>
                        <td class="text-end"><strong>${s.score}</strong></td>
                        <td class="text-end text-muted small">${s.date}</td>
                    </tr>
                    </#list>
                    </tbody>
                </table>
                <#else>
                <p class="text-muted mb-0">Aucun score.</p>
                </#if>
            </div>
        </div>
    </div>

    <div x-show="tab === 'users'" x-cloak>
        <div class="card shadow-sm">
            <div class="card-body">
                <#if users?size gt 0>
                <table class="table table-sm align-middle mb-0">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Login</th>
                        <th>Nom</th>
                        <th>Prénom</th>
                        <th>Date naissance</th>
                        <th>Logo</th>
                    </tr>
                    </thead>
                    <tbody>
                    <#list users as u>
                    <tr>
                        <td>${u.id}</td>
                        <td>${u.login}</td>
                        <td>${u.nom}</td>
                        <td>${u.prenom}</td>
                        <td class="text-muted small">${u.dateNaissance}</td>
                        <td>
                            <#if u.logo?has_content>
                            <img src="${u.logo}" alt="logo" width="24" height="24" class="rounded-circle border">
                            <#else>
                            <span class="text-muted">-</span>
                            </#if>
                        </td>
                    </tr>
                    </#list>
                    </tbody>
                </table>
                <#else>
                <p class="text-muted mb-0">Aucun utilisateur.</p>
                </#if>
            </div>
        </div>
    </div>
</div>

<style>
    [x-cloak] { display: none !important; }
</style>
</@layout.page>

<#import "layout.ftlh" as layout>
<@layout.page title="Comptes" active="comptes">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Comptes</h1>
        <p class="text-muted mb-0">Changer le mot de passe d'un utilisateur qui l'a oublié.</p>
    </div>
</div>

<#if error??>
<div class="alert alert-danger">${error}</div>
</#if>
<#if success??>
<div class="alert alert-success">${success}</div>
</#if>

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table align-middle mb-0">
            <thead class="table-light">
            <tr>
                <th></th>
                <th>Login</th>
                <th>Prénom</th>
                <th>Nom</th>
                <th>Nouveau mot de passe</th>
            </tr>
            </thead>
            <tbody>
            <#list comptes as c>
            <tr>
                <td style="width: 48px;">
                    <#if c.logo?has_content>
                    <img src="${c.logo}" alt="" width="32" height="32" class="rounded-circle border">
                    <#else>
                    <i class="bi bi-person-circle fs-4 text-secondary"></i>
                    </#if>
                </td>
                <td class="fw-bold">${c.login}</td>
                <td>${c.prenom!}</td>
                <td>${c.nom!}</td>
                <td>
                    <form method="post" action="/comptes/${c.id?c}/pass" class="d-flex gap-2"
                          x-data="{ voir: false }">
                        <input name="pass" :type="voir ? 'text' : 'password'" type="password"
                               class="form-control form-control-sm" style="max-width: 200px;"
                               placeholder="Nouveau mot de passe" required autocomplete="new-password">
                        <button type="button" class="btn btn-sm btn-outline-secondary" x-on:click="voir = !voir"
                                :title="voir ? 'Masquer' : 'Afficher'">
                            <i class="bi" :class="voir ? 'bi-eye-slash' : 'bi-eye'"></i>
                        </button>
                        <button type="submit" class="btn btn-sm btn-primary">
                            <i class="bi bi-key-fill me-1"></i>Changer
                        </button>
                    </form>
                </td>
            </tr>
            </#list>
            </tbody>
        </table>
    </div>
</div>
</@layout.page>

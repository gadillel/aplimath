<#import "layout.ftlh" as layout>
<@layout.page title="Connexion">
<div class="row justify-content-center">
    <div class="col-md-6 col-lg-5">
        <div class="card shadow-sm">
            <div class="card-body">
                <h1 class="h4 mb-4 text-center">Connexion</h1>

                <#if error??>
                <div class="alert alert-danger">${error}</div>
                </#if>
                <#if success??>
                <div class="alert alert-success">${success}</div>
                </#if>

                <form method="post" action="/login">
                    <div class="mb-3">
                        <label class="form-label" for="login">Login</label>
                        <input id="login" name="login" type="text" class="form-control" value="admin" required autofocus>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="pass">Mot de passe</label>
                        <input id="pass" name="pass" type="password" class="form-control" value="admin" required>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Se connecter</button>
                </form>

                <hr class="my-4">
                <p class="text-center mb-0">
                    Pas encore de compte ?
                    <a href="/register">Créer un compte</a>
                </p>
            </div>
        </div>
    </div>
</div>
</@layout.page>

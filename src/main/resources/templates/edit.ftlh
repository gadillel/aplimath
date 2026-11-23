<#import "layout.ftlh" as layout>
<@layout.page title="Édition du profil">
<div class="row justify-content-center">
    <div class="col-md-6 col-lg-5">
        <div class="card shadow-sm">
            <div class="card-body">
                <h1 class="h4 mb-4 text-center">Édition du profil</h1>

                <#if error??>
                <div class="alert alert-danger">${error}</div>
                </#if>
                <#if success??>
                <div class="alert alert-success">${success}</div>
                </#if>

                <div class="text-center mb-4">
                    <#if user.logo??>
                    <img src="${user.logo}" alt="logo" width="64" height="64" class="rounded-circle border">
                    </#if>
                </div>

                <form method="post" action="/user/edit" enctype="multipart/form-data">
                    <div class="row">
                        <div class="col-6 mb-3">
                            <label class="form-label" for="nom">Nom</label>
                            <input id="nom" name="nom" type="text" class="form-control" value="${user.nom}" required>
                        </div>
                        <div class="col-6 mb-3">
                            <label class="form-label" for="prenom">Prénom</label>
                            <input id="prenom" name="prenom" type="text" class="form-control" value="${user.prenom}" required>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="login">Login</label>
                        <input id="login" name="login" type="text" class="form-control" value="${user.login}" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="pass">Nouveau mot de passe</label>
                        <input id="pass" name="pass" type="password" class="form-control" placeholder="Laisser vide pour ne pas changer">
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="dateNaissance">Date de naissance</label>
                        <input id="dateNaissance" name="dateNaissance" type="date" class="form-control" value="${user.dateNaissance!}">
                    </div>

                    <div class="mb-3">
                        <label class="form-label d-block">Changer de mascotte</label>
                        <div class="d-flex flex-wrap gap-2" id="mascotteList">
                            <#list mascottes as mascote>
                            <label class="mascotte-option" title="${mascote}">
                                <input type="radio" name="logo" value="${mascote}" hidden
                                       ${((user.logo)! == '/image/mascote/' + mascote)?then('checked', '')}>
                                <img src="/image/mascote/${mascote}" alt="${mascote}" width="64" height="64"
                                     class="rounded-circle border mascotte-img" loading="lazy">
                            </label>
                            </#list>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label" for="fichier">Ou importez votre propre image</label>
                        <input id="fichier" name="fichier" type="file" class="form-control" accept="image/*">
                        <div class="form-text">L'image sera copiée dans le dossier photo et redimensionnée en 480x640.</div>
                        <img id="photoPreview" class="mt-2 rounded border d-none" width="120" alt="aperçu">
                    </div>

                    <button type="submit" class="btn btn-primary w-100">Enregistrer</button>
                </form>

                <script>
                    (function () {
                        const radios = document.querySelectorAll('#mascotteList input[name="logo"]');
                        const fichier = document.getElementById('fichier');
                        const preview = document.getElementById('photoPreview');

                        function clearMascotte() {
                            radios.forEach(r => r.checked = false);
                        }

                        radios.forEach(radio => {
                            radio.addEventListener('change', () => {
                                if (radio.checked) {
                                    fichier.value = '';
                                    preview.classList.add('d-none');
                                    preview.src = '';
                                }
                            });
                        });

                        fichier.addEventListener('change', () => {
                            if (fichier.files && fichier.files[0]) {
                                clearMascotte();
                                preview.src = URL.createObjectURL(fichier.files[0]);
                                preview.classList.remove('d-none');
                            }
                        });
                    })();
                </script>

                <style>
                    .mascotte-option {
                        cursor: pointer;
                    }
                    .mascotte-option .mascotte-img {
                        transition: transform .15s, box-shadow .15s;
                    }
                    .mascotte-option input:checked + .mascotte-img {
                        transform: scale(1.1);
                        box-shadow: 0 0 0 3px #0d6efd;
                    }
                </style>

                <hr class="my-4">
                <p class="text-center mb-0">
                    <a href="/">&larr; Retour à l'accueil</a>
                </p>
            </div>
        </div>
    </div>
</div>
</@layout.page>

<#macro page title active="">
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${title} - Aplimath</title>
    <link href="/css/bootstrap.min.css" rel="stylesheet">
    <link href="/css/bootstrap-icons.min.css" rel="stylesheet">
    <script defer src="/js/champs.js"></script>
    <script defer src="/js/alpine.min.js"></script>
</head>
<body class="bg-light">
<nav class="navbar navbar-dark bg-primary">
    <div class="d-flex justify-content-between align-items-center px-2" style="width:100%;">
        <a class="navbar-brand" href="/">Aplimath</a>
        <div class="d-flex align-items-center gap-3">
            <#if userLogin??>
            <div class="dropdown">
                <button class="btn btn-outline-light dropdown-toggle d-flex align-items-center gap-2" type="button"
                        data-bs-toggle="dropdown" aria-expanded="false">
                    <#if userLogo??>
                    <img src="${userLogo}" alt="logo" width="24" height="24" class="rounded-circle border border-white">
                    </#if>
                    <span class="fw-bold">${userLogin}</span>
                </button>
                <ul class="dropdown-menu dropdown-menu-end">
                    <li><a class="dropdown-item" href="/user/edit"><i class="bi bi-pencil-square me-2"></i>Édition</a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item text-danger" href="/logout"><i class="bi bi-box-arrow-right me-2"></i>Déconnexion</a></li>
                </ul>
            </div>
            <#else>
            <a class="nav-link text-white" href="/login">Connexion</a>
            </#if>
        </div>
    </div>
</nav>
<div class="d-flex" style="min-height: calc(100vh - 56px);">
    <aside class="bg-white border-end d-flex flex-column" style="width: 200px; flex-shrink: 0;">
        <ul class="nav flex-column py-3">
            <li class="nav-item">
                <a class="nav-link ${(active == 'home')?then('active', '')}" href="/">
                    <i class="bi bi-house-fill me-2"></i>Home
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link ${(active == 'algebre')?then('active', '')}" href="/algebre">
                    <i class="bi bi-calculator-fill me-2"></i>Algèbre
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link ${(active == 'geometrie')?then('active', '')}" href="/geometrie">
                    <i class="bi bi-triangle-fill me-2"></i>Géométrie
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link ${(active == 'heure')?then('active', '')}" href="/heure">
                    <i class="bi bi-clock-fill me-2"></i>Heure
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link ${(active == 'physique')?then('active', '')}" href="/physique">
                    <i class="bi bi-lightning-charge-fill me-2"></i>Physique
                </a>
            </li>
        </ul>
        <div class="mt-auto border-top">
            <ul class="nav flex-column py-3">
                <#if (userLogin!'') == 'admin'>
                <li class="nav-item">
                    <a class="nav-link ${(active == 'comptes')?then('active', '')}" href="/comptes">
                        <i class="bi bi-person-fill me-2"></i>Comptes
                    </a>
                </li>
                </#if>
                <li class="nav-item">
                    <a class="nav-link ${(active == 'bd')?then('active', '')}" href="/bd">
                        <i class="bi bi-database-fill me-2"></i>BD
                    </a>
                </li>
            </ul>
        </div>
    </aside>
    <main class="flex-grow-1 p-4">
        <#nested>
    </main>
</div>
<script src="/js/bootstrap.bundle.min.js"></script>
</body>
</html>
</#macro>


<#-- Ligne d'aide clavier en haut des exercices. flechesShow : expression Alpine pour n'afficher les flèches que s'il y a plusieurs cases. -->
<#macro aideClavier choix=false fleches=true flechesShow="">
<p class="text-muted small text-center mb-2">
    <#if choix>
    <i class="bi bi-arrow-left-square"></i> <i class="bi bi-arrow-right-square"></i> changer de réponse
    &nbsp;·&nbsp; <i class="bi bi-arrow-return-left"></i> Entrée pour valider
    <#else>
    <#if fleches><span<#if flechesShow?has_content> x-show="${flechesShow}"</#if>><i class="bi bi-arrow-left-square"></i> <i class="bi bi-arrow-right-square"></i> case précédente / suivante &nbsp;·&nbsp; </span></#if><i class="bi bi-arrow-return-left"></i> Entrée pour valider
    </#if>
</p>
</#macro>

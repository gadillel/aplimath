<#import "layout.ftlh" as layout>
<@layout.page title="Centrale nucléaire" active="physique">
<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
    <div>
        <h1 class="mb-1"><i class="bi bi-radioactive text-warning me-2"></i>Centrale nucléaire</h1>
        <p class="text-muted mb-0">Pilote le réacteur pour suivre la demande du réseau. Clique sur le réacteur, puis utilise les flèches <kbd>↑</kbd> <kbd>↓</kbd> (<kbd>Maj</kbd> pour aller plus vite) pour monter ou descendre les barres de contrôle.
            <#if onglet == "apprendre">Ici, pas de points : entraîne-toi sans conséquence.<#else>Tu pars avec 50 points ; à 0, tu es éliminé.</#if></p>
    </div>
    <a href="/physique" class="btn btn-outline-secondary"><i class="bi bi-arrow-left me-1"></i>Retour</a>
</div>

<ul class="nav nav-tabs mb-3">
    <li class="nav-item"><a class="nav-link<#if onglet == "apprendre"> active</#if>" href="/physique/nucleaire?onglet=apprendre"><i class="bi bi-book me-1"></i>Apprendre</a></li>
    <li class="nav-item"><a class="nav-link<#if onglet == "jeu1"> active</#if>" href="/physique/nucleaire?onglet=jeu1"><i class="bi bi-controller me-1"></i>Jeu niveau 1</a></li>
</ul>

<div class="card shadow-sm mb-3">
    <div class="card-body py-2">
        <div class="d-flex flex-wrap align-items-center gap-3">
            <div>
                <div class="fs-3 fw-bold font-monospace lh-1" id="horloge" title="jour et heure du jeu">0j 08h00</div>
                <div class="d-flex align-items-center gap-1 mt-1">
                    <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2" id="btnMoinsVite" title="ralentir (touche −)">−</button>
                    <span class="small font-monospace" id="valTemps" title="vitesse du temps : + / − pour changer, Espace pour la pause">1 s = 1 min</span>
                    <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2" id="btnPlusVite" title="accélérer (touche +)">+</button>
                </div>
            </div>
            <div>
                <button type="button" class="btn btn-sm btn-success" id="btnPause"><i class="bi bi-play-fill"></i> Reprendre</button>
                <div class="small text-muted mt-1"><kbd>Espace</kbd> pause · <kbd>+</kbd> <kbd>−</kbd> vitesse</div>
            </div>
            <div class="vr d-none d-md-block"></div>
            <div><div class="small text-muted">Demande du réseau</div><strong class="fs-5"><span id="valDemande">0</span> MW</strong> <span class="small text-muted">(<span id="valDemandePct">0</span> %)</span></div>
            <div><div class="small text-muted">Ta production</div><strong class="fs-5"><span id="valProd">0</span> MW</strong> <span id="valZone" class="badge bg-success" title="écart avec la demande du réseau">0 %</span></div>
            <div><div class="small text-muted">Prévision h+1</div><strong class="fs-5" id="valPrevision">0 MW</strong> <span class="small text-muted" id="valAlea"></span></div>
            <div class="text-center" id="blocPoints"<#if onglet == "apprendre"> hidden</#if>><div class="small text-muted">Points</div><span class="badge bg-primary fs-4" id="valPoints">10</span></div>
            <div class="ms-auto text-end" title="prévision des 6 prochaines heures">
                <svg id="courbeMini" viewBox="0 0 760 190" preserveAspectRatio="none" class="d-block" style="width: 220px; height: 40px;" aria-hidden="true"></svg>
            </div>
        </div>
    </div>
</div>

<div class="card shadow-sm mb-3">
    <div class="card-body p-2">
        <svg id="centrale" data-onglet="${onglet}" viewBox="0 0 1200 600" class="w-100 d-block" style="user-select: none;"
             role="img" aria-label="Schéma d'une centrale nucléaire">
            <defs>
                <linearGradient id="ciel" x1="0" y1="0" x2="0" y2="1">
                    <stop id="cielHaut" offset="0" stop-color="#8ec5f0"/>
                    <stop id="cielBas" offset="1" stop-color="#e3f1fb"/>
                </linearGradient>
                <linearGradient id="sol" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0" stop-color="#cfe3a8"/>
                    <stop offset="1" stop-color="#9cc46e"/>
                </linearGradient>
                <linearGradient id="acier" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0" stop-color="#7d868e"/>
                    <stop offset=".35" stop-color="#e8ecef"/>
                    <stop offset="1" stop-color="#6b747c"/>
                </linearGradient>
                <pattern id="cuivre" width="6" height="20" patternUnits="userSpaceOnUse">
                    <rect width="4" height="20" fill="#d07a33"/>
                    <rect x="4" width="2" height="20" fill="#7a3d12"/>
                </pattern>
                <!-- Rayures jaunes qui défilent : donnent l'impression que le rotor tourne -->
                <pattern id="motifRotor" width="20" height="12" patternUnits="userSpaceOnUse">
                    <rect width="20" height="12" fill="#3a3f44"/>
                    <rect width="20" height="2.5" fill="#ffd400"/>
                </pattern>
                <pattern id="motifAubes" width="14" height="14" patternUnits="userSpaceOnUse">
                    <rect width="14" height="14" fill="#4f5a63"/>
                    <path d="M-2 16 L16 -2" stroke="#d5dde2" stroke-width="3"/>
                </pattern>
                <pattern id="vagues" width="60" height="14" patternUnits="userSpaceOnUse">
                    <rect width="60" height="14" fill="#2a6db5"/>
                    <path d="M0 7 Q15 2 30 7 T60 7" stroke="#6fa8e0" stroke-width="2" fill="none"/>
                </pattern>
                <filter id="flou" x="-50%" y="-50%" width="200%" height="200%">
                    <feGaussianBlur stdDeviation="6"/>
                </filter>
                <filter id="flouLeger" x="-50%" y="-50%" width="200%" height="200%">
                    <feGaussianBlur stdDeviation="3"/>
                </filter>
                <clipPath id="clipGv">
                    <rect x="760" y="140" width="80" height="280" rx="40"/>
                </clipPath>
                <clipPath id="clipEnceinte">
                    <rect x="890" y="118" width="280" height="352"/>
                </clipPath>
            </defs>

            <!-- Paysage -->
            <rect width="1200" height="320" fill="url(#ciel)"/>
            <circle id="soleil" cx="300" cy="80" r="24" fill="#ffd84d" stroke="#ffe98a" stroke-width="6" opacity="0"/>
            <g id="nuagesCiel"></g>
            <rect y="320" width="1200" height="210" fill="url(#sol)"/>
            <rect id="nuit" y="320" width="1200" height="210" fill="#0b1d3a" opacity="0"/>
            <!-- Éoliennes (créées par nucleaire.js), elles tournent avec le vent -->
            <g id="eoliennes"></g>
            <text x="700" y="336" text-anchor="middle" class="etiq petite">Éoliennes</text>
            <text id="lblVent" x="700" y="349" text-anchor="middle" class="etiq petite"></text>
            <rect id="riviere" y="530" width="1200" height="70" fill="url(#vagues)"/>
            <text x="1185" y="585" text-anchor="end" class="etiq" style="fill: #fff; stroke: none;">Rivière</text>

            <!-- Ligne très haute tension (pylônes et câbles créés par nucleaire.js) -->
            <g id="tht"></g>
            <text x="70" y="200" text-anchor="middle" class="etiq">Ligne THT</text>
            <text x="70" y="215" text-anchor="middle" class="etiq petite">vers les maisons</text>

            <!-- Alternateur (coupé : on voit les bobines de cuivre et le rotor) -->
            <g id="alternateur">
                <rect x="212" y="295" width="20" height="10" fill="#6d757c"/>
                <rect x="230" y="255" width="140" height="90" fill="url(#acier)" stroke="#555"/>
                <ellipse cx="230" cy="300" rx="12" ry="45" fill="#8a939b" stroke="#555"/>
                <rect x="248" y="262" width="104" height="76" rx="3" fill="#2b2f33"/>
                <rect x="250" y="264" width="100" height="20" fill="url(#cuivre)"/>
                <rect x="250" y="316" width="100" height="20" fill="url(#cuivre)"/>
                <rect id="rotor" x="252" y="288" width="96" height="24" rx="4" fill="url(#motifRotor)"/>
                <rect x="252" y="288" width="96" height="24" rx="4" fill="none" stroke="#000" stroke-opacity=".4"/>
                <rect x="252" y="247" width="96" height="9" rx="2" fill="#555"/>
                <text x="300" y="365" text-anchor="middle" class="etiq">Alternateur</text>
            </g>

            <!-- Arbre commun turbine / alternateur -->
            <rect x="370" y="295" width="52" height="10" fill="#6d757c" stroke="#444" stroke-width=".5"/>

            <!-- Turbine à vapeur -->
            <g id="turbine">
                <polygon points="420,240 600,270 600,330 420,360" fill="url(#acier)" stroke="#555" stroke-width="1.5"/>
                <polygon id="aubes" points="432,253 588,279 588,321 432,347" fill="url(#motifAubes)"/>
                <rect x="420" y="297" width="180" height="6" fill="#2f3438"/>
                <text x="470" y="232" text-anchor="middle" class="etiq">Turbine</text>
            </g>

            <!-- Condenseur (la vapeur redevient de l'eau, refroidie par l'eau de la rivière) -->
            <g id="condenseur">
                <rect x="420" y="380" width="180" height="70" rx="8" fill="#dfe8ee" stroke="#556" stroke-width="2"/>
                <rect x="424" y="440" width="172" height="7" rx="3" fill="#4a90d9"/>
                <text x="490" y="470" text-anchor="middle" class="etiq">Condenseur</text>
            </g>

            <!-- Générateur de vapeur (échangeur entre circuit primaire et secondaire) -->
            <g id="gv">
                <rect x="760" y="140" width="80" height="280" rx="40" fill="#eef3f7" stroke="#556" stroke-width="3"/>
                <g clip-path="url(#clipGv)">
                    <rect x="760" y="300" width="80" height="120" fill="#4a90d9" opacity=".85"/>
                    <g id="bulles"></g>
                </g>
                <text x="800" y="92" text-anchor="middle" class="etiq">Générateur de vapeur</text>
            </g>

            <!-- Bâtiment réacteur, coupé -->
            <g id="enceinte">
                <path d="M880 470 V230 A150 150 0 0 1 1180 230 V470 Z" fill="#f3f5f7" stroke="#a3a9ae" stroke-width="14"/>
                <rect x="1030" y="103" width="40" height="15" rx="2" fill="#6d757c"/>
                <text x="1030" y="492" text-anchor="middle" class="etiq">Bâtiment réacteur</text>
            </g>

            <!-- Tuyaux, flèches et pompes (créés par nucleaire.js) -->
            <g id="tuyaux"></g>

            <!-- Pressuriseur : maintient 155 bar ; sa soupape s'ouvre si la pression devient trop forte -->
            <g id="pressuriseur">
                <rect x="917" y="260" width="8" height="30" fill="#0f5f86"/>
                <rect x="906" y="178" width="30" height="86" rx="15" fill="#eef3f7" stroke="#556" stroke-width="2.5"/>
                <rect x="909" y="214" width="24" height="47" rx="11" fill="#2fb8ec"/>
                <line x1="921" y1="178" x2="921" y2="166" stroke="#556" stroke-width="4"/>
                <polygon points="914,152 928,152 921,160" fill="#c62828" stroke="#37474f"/>
                <polygon points="914,168 928,168 921,160" fill="#c62828" stroke="#37474f"/>
                <g id="panache" opacity="0" filter="url(#flouLeger)">
                    <circle cx="921" cy="150" r="5" fill="#fff"/><circle cx="921" cy="150" r="5" fill="#fff"/>
                    <circle cx="921" cy="150" r="5" fill="#fff"/><circle cx="921" cy="150" r="5" fill="#fff"/>
                    <circle cx="921" cy="150" r="5" fill="#fff"/><circle cx="921" cy="150" r="5" fill="#fff"/>
                </g>
            </g>
            <text x="942" y="196" class="etiq petite">Pressuriseur</text>
            <text x="932" y="164" class="etiq petite">Soupape</text>
            <text id="lblPression" x="942" y="211" class="etiq petite" style="fill: #b02a37;">155 bar</text>
            <text id="lblChaude" x="945" y="282" text-anchor="middle" class="etiq petite" style="fill: #c2410c;"></text>
            <text id="lblFroide" x="922" y="438" text-anchor="middle" class="etiq petite" style="fill: #0f5f86;"></text>
            <text id="lblVapeur" x="680" y="100" text-anchor="middle" class="etiq petite"></text>
            <text id="lblAlim" x="748" y="462" text-anchor="middle" class="etiq petite"></text>
            <text id="lblRiviere" x="342" y="520" text-anchor="end" class="etiq petite"></text>

            <!-- Réacteur : cuve ouverte, combustible et barres de contrôle -->
            <g id="reacteur" style="cursor: pointer;">
                <rect x="975" y="95" width="150" height="370" fill="transparent"/>
                <path id="eauCuve" d="M994 250 V420 A56 36 0 0 0 1106 420 V250 Z" fill="#2f7fc0"/>
                <path id="lueurCuve" d="M998 256 V418 A52 32 0 0 0 1102 418 V256 Z" fill="#8fe9ff" filter="url(#flou)" opacity="0"/>
                <path d="M994 251 Q1008 246 1022 251 T1050 251 T1078 251 T1106 251" stroke="#b9e6ff" stroke-width="2" fill="none"/>
                <g id="combustible"></g>
                <rect x="1000" y="425" width="100" height="5" fill="#5c6770"/>
                <g clip-path="url(#clipEnceinte)">
                    <g id="barres"></g>
                </g>
                <path d="M990 222 V420 A60 40 0 0 0 1110 420 V222" stroke="#5c6770" stroke-width="8" fill="none"/>
                <rect x="978" y="218" width="24" height="8" fill="#5c6770"/>
                <rect x="1098" y="218" width="24" height="8" fill="#5c6770"/>
                <rect id="selection" x="972" y="92" width="156" height="376" rx="8" fill="none"
                      stroke="#f5b800" stroke-width="3" stroke-dasharray="10 6" visibility="hidden"/>
                <text id="aideFleches" x="1050" y="150" text-anchor="middle" class="etiq" visibility="hidden">↑ ↓</text>
            </g>
            <text x="1076" y="114" class="etiq petite">Barres de contrôle</text>
            <text x="1114" y="380" class="etiq petite">Combustible</text>
            <text x="1114" y="268" class="etiq petite">Cuve</text>
        </svg>
    </div>
</div>

<div class="row g-3 mb-3">
    <div class="col-md-6 col-xl-3">
        <div class="card shadow-sm h-100">
            <div class="card-body">
                <h2 class="h6">Barres de contrôle</h2>
                <div class="d-flex align-items-center gap-2 mb-2">
                    <button type="button" class="btn btn-outline-primary" id="btnMonter" title="Monter les barres (↑)"><i class="bi bi-arrow-up"></i> Monter</button>
                    <button type="button" class="btn btn-outline-primary" id="btnDescendre" title="Descendre les barres (↓)"><i class="bi bi-arrow-down"></i> Descendre</button>
                </div>
                <div class="small">Remontées à <strong id="valRetrait">0</strong> % <span class="text-muted">(75 % = 100 % de puissance)</span></div>
                <div class="progress mt-1 mb-2" style="height: 8px;"><div id="barRetrait" class="progress-bar bg-secondary" style="width: 0;"></div></div>
                <div class="small">Puissance visée par les barres : <strong><span id="valEquilibre">0</span> %</strong></div>
                <div class="small" title="Le xénon 135 vient de la fission ; il absorbe les neutrons. Il s'accumule en quelques heures et augmente encore pendant ~8 h après une baisse de puissance.">
                    Empoisonnement xénon : <strong>−<span id="valXenon">0</span> %</strong> <i class="bi bi-info-circle text-muted"></i></div>
                <hr class="my-2">
                <div class="row text-center g-1">
                    <div class="col-6"><div class="h5 mb-0"><span id="valPuissance">0</span> %</div><div class="small text-muted">puissance</div></div>
                    <div class="col-6"><div class="h5 mb-0"><span id="valElectricite">0</span> MW</div><div class="small text-muted">électrique</div></div>
                    <div class="col-6"><div class="h6 mb-0"><span id="valThermique">0</span> MW</div><div class="small text-muted">chaleur du cœur</div></div>
                    <div class="col-6"><div class="h6 mb-0"><span id="valVitesse">0</span></div><div class="small text-muted">tr/min turbine (50 Hz)</div></div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-xl-3">
        <div class="card shadow-sm h-100">
            <div class="card-body">
                <h2 class="h6 mb-1">Circuit primaire <span class="badge text-bg-info">eau sous pression</span></h2>
                <div class="small text-muted mb-2">Eau ordinaire (H₂O) avec un peu d'acide borique, gardée liquide par la pression.</div>
                <div class="d-flex justify-content-between align-items-center">
                    <div>Pression : <strong class="fs-5"><span id="valPression">155</span> bar</strong></div>
                    <span id="etatPression" class="badge bg-success">Normale</span>
                </div>
                <div class="jauge my-2"><div id="curseurPression" class="jauge-curseur"></div></div>
                <div class="small text-muted jauge-legende">
                    <span style="left: 0;">140</span><span style="left: 42.9%;" title="pression normale">155</span><span style="left: 62.9%;" title="ouverture de la soupape">162</span><span style="left: 74.3%;" title="arrêt automatique du réacteur">166</span><span style="left: 91.4%;" title="pression de calcul de la cuve">172</span>
                </div>
                <div class="small text-muted">162 : soupape · 166 : arrêt automatique · 172 : limite de la cuve</div>
                <ul class="list-unstyled small mb-0 mt-2">
                    <li><span>Sortie du cœur (branche chaude) : <strong><span id="valTchaude">286</span> °C</strong></span></li>
                    <li>Entrée du cœur (branche froide) : <strong><span id="valTfroide">286</span> °C</strong></li>
                    <li>Marge avant ébullition : <strong><span id="valMarge">59</span> °C</strong></li>
                </ul>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-xl-3">
        <div class="card shadow-sm h-100">
            <div class="card-body">
                <h2 class="h6">Météo en direct <span class="small text-muted fw-normal">(prévu)</span></h2>
                <div class="d-flex align-items-center gap-3 mb-2">
                    <i id="meteoIcone" class="bi bi-sun fs-1"></i>
                    <div class="small">
                        <div><strong id="meteoCiel">ensoleillé</strong></div>
                        <div>Nuages : <strong><span id="meteoNuages">0</span> %</strong> <span class="text-muted">(<span id="meteoNuagesPrev">0</span>)</span></div>
                        <div>Température : <strong><span id="meteoTemp">0</span> °C</strong> <span class="text-muted">(<span id="meteoTempPrev">0</span>)</span></div>
                    </div>
                </div>
                <div class="small">Vent : <strong><span id="meteoVent">0</span> km/h</strong> <span class="text-muted">(<span id="meteoVentPrev">0</span>)</span> — <span id="meteoVentTexte">calme</span></div>
                <div class="progress mt-1 mb-2" style="height: 8px;" title="éoliennes arrêtées au-delà de 90 km/h"><div id="barVent" class="progress-bar bg-info" style="width: 0;"></div></div>
                <div class="small text-muted">Écart de la demande dû à la météo :</div>
                <table class="table table-sm small mb-0">
                    <tr><td><i class="bi bi-sun"></i> moins / plus de solaire</td><td class="text-end"><span id="effSolaire"></span></td></tr>
                    <tr><td><i class="bi bi-wind"></i> moins / plus d’éolien</td><td class="text-end"><span id="effEolien"></span></td></tr>
                    <tr><td><i class="bi bi-thermometer-half"></i> chauffages</td><td class="text-end"><span id="effChauffage"></span></td></tr>
                    <tr><td><i class="bi bi-people"></i> consommation</td><td class="text-end"><span id="effConso"></span></td></tr>
                    <tr class="fw-bold"><td>Total <span id="effBorne" class="badge bg-light text-dark" hidden>limité à ±5</span></td><td class="text-end"><span id="effTotal"></span></td></tr>
                </table>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-xl-3">
        <div class="card shadow-sm h-100">
            <div class="card-body">
                <h2 class="h6 mb-1">Circuit secondaire <span class="badge text-bg-secondary">eau → vapeur</span></h2>
                <div class="small text-muted mb-2">Eau pure, séparée du primaire : elle bout dans le générateur de vapeur.</div>
                <ul class="list-unstyled small mb-2">
                    <li>Vapeur vers la turbine : <strong><span id="valTvapeur">286</span> °C</strong>, <strong><span id="valPvapeur">70,6</span> bar</strong></li>
                    <li>Eau qui revient au générateur : <strong><span id="valTalim">60</span> °C</strong></li>
                    <li>Condenseur : <strong><span id="valCondenseur">25</span> °C</strong>, 0,05 bar (presque le vide)</li>
                </ul>
                <h2 class="h6 mb-1">Refroidissement <span class="badge text-bg-primary">eau de rivière</span></h2>
                <div class="small">Entre à <strong>12 °C</strong>, ressort à <strong><span id="valRiviereSortie">12</span> °C</strong>.</div>
            </div>
        </div>
    </div>
</div>

<div class="row g-3">
    <div class="col-lg-8">
        <div class="card shadow-sm h-100">
            <div class="card-body">
                <h2 class="h6">Demande et prévision des 24 prochaines heures (en % de 1 000 MW)</h2>
                <svg id="courbe" viewBox="0 0 760 190" class="w-100 d-block"></svg>
                <div class="small text-muted">
                    <span class="legende" style="border-top: 2px dashed #6c757d;"></span> prévision (±5 %)
                    <span class="legende ms-2" style="border-top: 3px solid #fd7e14;"></span> demande
                    <span class="legende ms-2" style="background: rgba(25,135,84,.35); height: 10px;"></span> ±5 % : +1
                    <span class="legende ms-2" style="background: rgba(255,193,7,.3); height: 10px;"></span> ±15 % : 0, au-delà −1
                    <span class="legende ms-2" style="border-top: 3px solid #0d6efd;"></span> ta production (rouge = −1)
                </div>
            </div>
        </div>
    </div>
    <div class="col-lg-4">
        <div class="card shadow-sm h-100">
            <div class="card-body">
                <h2 class="h6">Messages du régulateur et météo</h2>
                <ul id="journal" class="list-group journal"></ul>
            </div>
        </div>
    </div>
</div>

<div id="bulletin" class="nuc-voile" hidden>
    <div class="card shadow-lg nuc-boite">
        <div class="card-body">
            <div id="bulletinContenu"></div>
            <svg id="bulletinCourbe" viewBox="0 0 760 190" class="w-100 d-block mb-2"></svg>
            <div class="text-end"><button type="button" class="btn btn-primary" id="btnContinuer"></button>
                <div class="small text-muted mt-1">ou touche <kbd>Entrée</kbd></div></div>
        </div>
    </div>
</div>

<style>
    #centrale .etiq {
        font: 600 13px system-ui, sans-serif;
        fill: #263238;
        stroke: #fff;
        stroke-width: 3px;
        paint-order: stroke;
    }
    #centrale .etiq.petite { font-size: 11px; }
    #reacteur:hover #selection { visibility: visible; stroke-opacity: .5; }
    .jauge { position: relative; height: 14px; border-radius: 7px;
        background: linear-gradient(to right, #198754 0%, #198754 51.4%, #ffc107 51.4%, #ffc107 62.9%,
            #fd7e14 62.9%, #fd7e14 74.3%, #dc3545 74.3%); }
    .jauge-curseur { position: absolute; top: -4px; width: 4px; height: 22px; margin-left: -2px;
        background: #212529; border-radius: 2px; transition: left .4s; }
    .jauge-legende { position: relative; height: 1.1rem; font-size: .7rem; }
    .jauge-legende span { position: absolute; transform: translateX(-50%); }
    .jauge-legende span:first-child { transform: none; }
    .legende { display: inline-block; width: 22px; vertical-align: middle; }
    .journal { max-height: 300px; overflow-y: auto; }
    .nuc-voile { position: fixed; inset: 0; z-index: 1050; background: rgba(0, 0, 0, .45);
        display: flex; align-items: center; justify-content: center; padding: 16px; }
    .nuc-voile[hidden] { display: none; }
    .nuc-boite { max-width: 820px; width: 100%; max-height: 95vh; overflow-y: auto; }
    @keyframes flashPlus { from { background-color: #198754; transform: scale(1.3); } }
    @keyframes flashMoins { from { background-color: #dc3545; transform: scale(1.3); } }
    .flash-plus { animation: flashPlus .8s; }
    .flash-moins { animation: flashMoins .8s; }
    #reacteur.choisi #selection, #reacteur.choisi #aideFleches { visibility: visible; stroke-opacity: 1; }
</style>
<script src="/js/nucleaire.js"></script>
</@layout.page>

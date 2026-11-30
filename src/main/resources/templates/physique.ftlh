<#import "layout.ftlh" as layout>
<@layout.page title="Physique" active="physique">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Physique</h1>
        <p class="text-muted mb-0">Choisissez une activité pour commencer à travailler.</p>
    </div>
</div>

<div class="row g-4">
    <div class="col-6 col-md-4 col-lg-3">
        <a href="/physique/mesure?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-primary bg-opacity-10 text-primary">
                        <i class="bi bi-rulers"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Mesures</h2>
                    <p class="text-muted small mt-1 mb-0">longueurs, masses, contenances</p>
                    <p class="text-muted small mb-0">5 L = 5 000 mL</p>
                </div>
            </div>
        </a>
    </div>
    <div class="col-6 col-md-4 col-lg-3">
        <a href="/physique/nucleaire" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-warning bg-opacity-10 text-warning">
                        <i class="bi bi-radioactive"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Nucléaire</h2>
                    <p class="text-muted small mt-1 mb-0">piloter une centrale</p>
                    <p class="text-muted small mb-0">du réacteur à la ligne THT</p>
                </div>
            </div>
        </a>
    </div>
</div>

<style>
    .operation-card {
        cursor: pointer;
        transition: transform .15s, box-shadow .15s;
    }
    .operation-card:hover {
        transform: translateY(-4px);
        box-shadow: 0 .5rem 1rem rgba(0, 0, 0, .15) !important;
    }
    .operation-icon {
        width: 72px;
        height: 72px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 2rem;
    }
</style>
</@layout.page>

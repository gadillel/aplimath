<#import "layout.ftlh" as layout>
<@layout.page title="Géométrie" active="geometrie">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Géométrie</h1>
        <p class="text-muted mb-0">Choisissez une activité pour commencer à travailler.</p>
    </div>
</div>

<div class="row g-4">
    <div class="col-6 col-md-4 col-lg-3">
        <a href="/geometrie/forme?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-primary bg-opacity-10 text-primary">
                        <i class="bi bi-shapes"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Reconnaître les formes</h2>
                    <p class="text-muted small mt-1 mb-0">carré, rectangle, cercle, triangle</p>
                </div>
            </div>
        </a>
    </div>

    <div class="col-6 col-md-4 col-lg-3">
        <div class="card shadow-sm text-center h-100 operation-card opacity-50">
            <div class="card-body d-flex flex-column align-items-center justify-content-center">
                <div class="operation-icon bg-success bg-opacity-10 text-success">
                    <i class="bi bi-rulers"></i>
                </div>
                <h2 class="h5 mt-3 mb-0">Périmètres</h2>
                <p class="text-muted small mt-1 mb-0">bientôt disponible</p>
            </div>
        </div>
    </div>

    <div class="col-6 col-md-4 col-lg-3">
        <div class="card shadow-sm text-center h-100 operation-card opacity-50">
            <div class="card-body d-flex flex-column align-items-center justify-content-center">
                <div class="operation-icon bg-warning bg-opacity-10 text-warning">
                    <i class="bi bi-bounding-box"></i>
                </div>
                <h2 class="h5 mt-3 mb-0">Aires</h2>
                <p class="text-muted small mt-1 mb-0">bientôt disponible</p>
            </div>
        </div>
    </div>

    <div class="col-6 col-md-4 col-lg-3">
        <div class="card shadow-sm text-center h-100 operation-card opacity-50">
            <div class="card-body d-flex flex-column align-items-center justify-content-center">
                <div class="operation-icon bg-danger bg-opacity-10 text-danger">
                    <i class="bi bi-pencil"></i>
                </div>
                <h2 class="h5 mt-3 mb-0">Angles</h2>
                <p class="text-muted small mt-1 mb-0">bientôt disponible</p>
            </div>
        </div>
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

<#import "layout.ftlh" as layout>
<@layout.page title="Algèbre" active="algebre">
<div class="row mb-4">
    <div class="col">
        <h1 class="mb-1">Algèbre</h1>
        <p class="text-muted mb-0">Choisissez une opération pour commencer à travailler.</p>
    </div>
</div>

<div class="row g-4">
    <div class="col-6 col-md-4 col-lg-3">
        <a href="/algebre/addition?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-primary bg-opacity-10 text-primary">
                        <i class="bi bi-plus-lg"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Addition</h2>
                    <p class="text-muted small mt-1 mb-0">2 + 2 = 4</p>
                </div>
            </div>
        </a>
    </div>

    <div class="col-6 col-md-4 col-lg-3">
        <a href="/algebre/soustraction?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-danger bg-opacity-10 text-danger">
                        <i class="bi bi-dash-lg"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Soustraction</h2>
                    <p class="text-muted small mt-1 mb-0">5 - 3 = 2</p>
                </div>
            </div>
        </a>
    </div>

    <div class="col-6 col-md-4 col-lg-3">
        <a href="/algebre/multiplication?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-success bg-opacity-10 text-success">
                        <i class="bi bi-x-lg"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Multiplication</h2>
                    <p class="text-muted small mt-1 mb-0">3 × 4 = 12</p>
                </div>
            </div>
        </a>
    </div>

    <div class="col-6 col-md-4 col-lg-3">
        <a href="/algebre/division?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-warning bg-opacity-10 text-warning">
                        <i class="bi bi-slash-lg"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Division</h2>
                    <p class="text-muted small mt-1 mb-0">8 ÷ 2 = 4</p>
                </div>
            </div>
        </a>
    </div>
    <div class="col-6 col-md-4 col-lg-3">
        <a href="/algebre/fraction?niveau=1" class="text-decoration-none">
            <div class="card shadow-sm text-center h-100 operation-card">
                <div class="card-body d-flex flex-column align-items-center justify-content-center">
                    <div class="operation-icon bg-info bg-opacity-10 text-info">
                        <i class="bi bi-pie-chart"></i>
                    </div>
                    <h2 class="h5 mt-3 mb-0">Fraction</h2>
                    <p class="text-muted small mt-1 mb-0">1/4 + 2/4 = 3/4</p>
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

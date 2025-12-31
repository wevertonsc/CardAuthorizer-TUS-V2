#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
#| TUS - Technology University Shannon - Athlone            |
#| Container Design and Deployment - (AL_KCNCM_9_1) 29433	|
#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
#| Candidate: Weverton de Souza Castanho		            |
#| Email: wevertonsc@gmail.com				                |
#| Data: 31.DECEMBER.2025					                |
#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +

# ===================================
# Card Authorizer - Kubernetes Deploy Script (PowerShell)
# ===================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Card Authorizer - Kubernetes Deployment" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Function to print colored output
function Print-Status {
    param([string]$Message)
    Write-Host "[OK] " -ForegroundColor Green -NoNewline
    Write-Host $Message
}

function Print-Warning {
    param([string]$Message)
    Write-Host "[WARN] " -ForegroundColor Yellow -NoNewline
    Write-Host $Message
}

function Print-Error {
    param([string]$Message)
    Write-Host "[ERROR] " -ForegroundColor Red -NoNewline
    Write-Host $Message
}

# Check if kubectl is installed
try {
    $null = Get-Command kubectl -ErrorAction Stop
    Print-Status "kubectl is installed"
} catch {
    Print-Error "kubectl is not installed. Please install kubectl first."
    Write-Host "Download from: https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/"
    exit 1
}

# Check if Docker is running
try {
    $null = docker ps 2>$null
    Print-Status "Docker is running"
} catch {
    Print-Error "Docker is not running. Please start Docker Desktop."
    exit 1
}

# Check if Docker image exists
$dockerImages = docker images --format "{{.Repository}}" 2>$null
if ($dockerImages -notcontains "card-authorizer") {
    Print-Warning "Docker image 'card-authorizer:latest' not found."
    Write-Host "Building Docker image..."
    docker build -t card-authorizer:latest .
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Docker image built successfully"
    } else {
        Print-Error "Failed to build Docker image"
        exit 1
    }
} else {
    Print-Status "Docker image 'card-authorizer:latest' found"
}

# Apply Kubernetes manifests
Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Deploying to Kubernetes..." -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if k8s directory exists
if (-not (Test-Path "k8s")) {
    Print-Error "k8s directory not found. Please ensure k8s manifests exist in the current directory."
    exit 1
}

# Verify all required manifest files exist
$requiredFiles = @(
    "k8s/00-namespace.yaml",
    "k8s/01-configmap.yaml",
    "k8s/02-secrets.yaml",
    "k8s/03-mysql.yaml",
    "k8s/03-mysql-init-configmap.yaml",
    "k8s/04-elasticsearch.yaml",
    "k8s/05-logstash.yaml",
    "k8s/06-kibana.yaml",
    "k8s/07-card-authorizer.yaml"
)

$missingFiles = @()
foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Print-Error "Missing required manifest files:"
    foreach ($file in $missingFiles) {
        Write-Host "  - $file" -ForegroundColor Red
    }
    exit 1
}

try {
    Print-Status "Creating namespace..."
    kubectl apply -f k8s/00-namespace.yaml
    if ($LASTEXITCODE -ne 0) { throw "Failed to create namespace" }

    Print-Status "Creating ConfigMaps..."
    kubectl apply -f k8s/01-configmap.yaml
    kubectl apply -f k8s/03-mysql-init-configmap.yaml

    Print-Status "Creating Secrets..."
    kubectl apply -f k8s/02-secrets.yaml

    Print-Status "Deploying MySQL..."
    kubectl apply -f k8s/03-mysql.yaml

    Print-Status "Waiting for MySQL to be ready (max 5 minutes)..."
    kubectl wait --for=condition=ready pod -l app=mysql -n card-authorizer --timeout=300s
    if ($LASTEXITCODE -ne 0) {
        Print-Warning "MySQL pods may not be ready yet. Continuing anyway..."
    } else {
        Print-Status "MySQL is ready"
    }

    Print-Status "Deploying Elasticsearch..."
    kubectl apply -f k8s/04-elasticsearch.yaml

    Print-Status "Waiting for Elasticsearch to be ready (max 5 minutes)..."
    kubectl wait --for=condition=ready pod -l app=elasticsearch -n card-authorizer --timeout=300s
    if ($LASTEXITCODE -ne 0) {
        Print-Warning "Elasticsearch pods may not be ready yet. Continuing anyway..."
    } else {
        Print-Status "Elasticsearch is ready"
    }

    Print-Status "Deploying Logstash..."
    kubectl apply -f k8s/05-logstash.yaml

    Print-Status "Deploying Kibana..."
    kubectl apply -f k8s/06-kibana.yaml

    Print-Status "Deploying Card Authorizer (3 replicas)..."
    kubectl apply -f k8s/07-card-authorizer.yaml

    Print-Status "Waiting for Card Authorizer pods to be ready (max 5 minutes)..."
    kubectl wait --for=condition=ready pod -l app=card-authorizer -n card-authorizer --timeout=300s
    if ($LASTEXITCODE -ne 0) {
        Print-Warning "Card Authorizer pods may not be ready yet. Check status with: kubectl get pods -n card-authorizer"
    } else {
        Print-Status "Card Authorizer is ready"
    }

    Write-Host ""
    Write-Host "======================================" -ForegroundColor Green
    Write-Host "Deployment Complete!" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Green
    Write-Host ""

    # Display deployment status
    Write-Host "Pod Status:" -ForegroundColor Cyan
    kubectl get pods -n card-authorizer -o wide

    Write-Host ""
    Write-Host "Services:" -ForegroundColor Cyan
    kubectl get services -n card-authorizer

    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "Access Information:" -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Card Authorizer API:" -ForegroundColor Yellow
    Write-Host "  - NodePort:  " -NoNewline; Write-Host "http://localhost:30080" -ForegroundColor Green
    Write-Host "  - Internal:  " -NoNewline; Write-Host "http://card-authorizer-service:8080" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Kibana Dashboard:" -ForegroundColor Yellow
    Write-Host "  - NodePort:  " -NoNewline; Write-Host "http://localhost:30561" -ForegroundColor Green
    Write-Host "  - Internal:  " -NoNewline; Write-Host "http://kibana-service:5601" -ForegroundColor Gray
    Write-Host ""
    Write-Host "MySQL:" -ForegroundColor Yellow
    Write-Host "  - Internal:  " -NoNewline; Write-Host "mysql-service:3306" -ForegroundColor Gray
    Write-Host "  - Database:  " -NoNewline; Write-Host "card_authorizer" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Elasticsearch:" -ForegroundColor Yellow
    Write-Host "  - Internal:  " -NoNewline; Write-Host "http://elasticsearch-service:9200" -ForegroundColor Gray
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host ""
    Print-Status "Deployment completed successfully!"
    Write-Host ""
    
    Write-Host "Useful Commands:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "View logs:" -ForegroundColor Cyan
    Write-Host "  kubectl logs -f -l app=card-authorizer -n card-authorizer"
    Write-Host ""
    Write-Host "Access a pod:" -ForegroundColor Cyan
    Write-Host "  kubectl exec -it <pod-name> -n card-authorizer -- /bin/sh"
    Write-Host ""
    Write-Host "Scale the application:" -ForegroundColor Cyan
    Write-Host "  kubectl scale deployment card-authorizer -n card-authorizer --replicas=5"
    Write-Host ""
    Write-Host "Port forward (alternative to NodePort):" -ForegroundColor Cyan
    Write-Host "  kubectl port-forward -n card-authorizer service/card-authorizer-service 8080:8080"
    Write-Host ""
    Write-Host "Delete the deployment:" -ForegroundColor Cyan
    Write-Host "  kubectl delete namespace card-authorizer"
    Write-Host ""
    Write-Host "Watch pod status:" -ForegroundColor Cyan
    Write-Host "  kubectl get pods -n card-authorizer -w"
    Write-Host ""

} catch {
    Print-Error "Deployment failed: $_"
    Write-Host ""
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "  - Check pod status: kubectl get pods -n card-authorizer"
    Write-Host "  - Check logs: kubectl logs -l app=card-authorizer -n card-authorizer"
    Write-Host "  - Describe pod: kubectl describe pod <pod-name> -n card-authorizer"
    Write-Host "  - Check events: kubectl get events -n card-authorizer --sort-by='.lastTimestamp'"
    exit 1
}

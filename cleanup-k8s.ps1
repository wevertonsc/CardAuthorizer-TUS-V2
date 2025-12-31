# ===================================
# TUS - Technology University Shannon - Athlone
# Container Design and Deployment - (AL_KCNCM_9_1) 29433
# ===================================
# Candidate: Weverton de Souza Castanho
# Email: wevertonsc@gmail.com
# Date: 31.DECEMBER.2025
# ===================================

# Card Authorizer - Kubernetes Cleanup Script (PowerShell - Interactive)
# ===================================

$ErrorActionPreference = "Continue"

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Kubernetes Cleanup Script" -ForegroundColor Cyan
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

function Print-Info {
    param([string]$Message)
    Write-Host "[INFO] " -ForegroundColor Blue -NoNewline
    Write-Host $Message
}

# Check if kubectl is installed
try {
    $null = Get-Command kubectl -ErrorAction Stop
} catch {
    Print-Error "kubectl is not installed or not in PATH"
    exit 1
}

# Show menu
function Show-Menu {
    Write-Host "What would you like to do?" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Delete card-authorizer namespace (removes everything)" -ForegroundColor Cyan
    Write-Host "2. Delete individual components (selective cleanup)" -ForegroundColor Cyan
    Write-Host "3. Delete only the application (keep databases and ELK)" -ForegroundColor Cyan
    Write-Host "4. View current status" -ForegroundColor Cyan
    Write-Host "5. Delete ALL Kubernetes resources in cluster (DANGEROUS!)" -ForegroundColor Red
    Write-Host "6. Uninstall Helm release" -ForegroundColor Cyan
    Write-Host "7. Exit" -ForegroundColor Cyan
    Write-Host ""
}

# Function to delete namespace
function Delete-Namespace {
    param([string]$Namespace = "card-authorizer")
    
    Write-Host ""
    Print-Warning "This will delete EVERYTHING in namespace: $Namespace"
    $confirm = Read-Host "Continue? (yes/no)"
    
    if ($confirm -ne "yes") {
        Print-Warning "Operation cancelled"
        return
    }
    
    Print-Info "Deleting namespace: $Namespace..."
    kubectl delete namespace $Namespace --ignore-not-found=true
    
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Namespace deleted"
        Print-Info "Waiting for cleanup (15 seconds)..."
        Start-Sleep -Seconds 15
    } else {
        Print-Error "Failed to delete namespace"
    }
}

# Function to delete components selectively
function Delete-Components {
    Write-Host ""
    Write-Host "Select components to delete:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Card Authorizer application only" -ForegroundColor Cyan
    Write-Host "2. MySQL only" -ForegroundColor Cyan
    Write-Host "3. Elasticsearch only" -ForegroundColor Cyan
    Write-Host "4. Logstash only" -ForegroundColor Cyan
    Write-Host "5. Kibana only" -ForegroundColor Cyan
    Write-Host "6. All ELK Stack (Elasticsearch + Logstash + Kibana)" -ForegroundColor Cyan
    Write-Host "7. Everything (Card Authorizer + MySQL + ELK)" -ForegroundColor Cyan
    Write-Host "8. Cancel" -ForegroundColor Cyan
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (1-8)"
    
    switch ($choice) {
        "1" {
            Print-Info "Deleting Card Authorizer..."
            kubectl delete -f k8s/07-card-authorizer.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "Card Authorizer deleted"
        }
        "2" {
            Print-Info "Deleting MySQL..."
            kubectl delete -f k8s/03-mysql.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/03-mysql-init-configmap.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "MySQL deleted"
        }
        "3" {
            Print-Info "Deleting Elasticsearch..."
            kubectl delete -f k8s/04-elasticsearch.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "Elasticsearch deleted"
        }
        "4" {
            Print-Info "Deleting Logstash..."
            kubectl delete -f k8s/05-logstash.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "Logstash deleted"
        }
        "5" {
            Print-Info "Deleting Kibana..."
            kubectl delete -f k8s/06-kibana.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "Kibana deleted"
        }
        "6" {
            Print-Info "Deleting ELK Stack..."
            kubectl delete -f k8s/06-kibana.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/05-logstash.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/04-elasticsearch.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "ELK Stack deleted"
        }
        "7" {
            Print-Info "Deleting everything..."
            kubectl delete -f k8s/07-card-authorizer.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/06-kibana.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/05-logstash.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/04-elasticsearch.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/03-mysql.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/03-mysql-init-configmap.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/01-configmap.yaml --ignore-not-found=true -n card-authorizer
            kubectl delete -f k8s/02-secrets.yaml --ignore-not-found=true -n card-authorizer
            Print-Status "All components deleted"
        }
        "8" {
            Print-Warning "Operation cancelled"
        }
        default {
            Print-Error "Invalid choice"
        }
    }
}

# Function to delete only application
function Delete-Application {
    Write-Host ""
    Print-Warning "This will delete only the Card Authorizer application"
    Print-Info "MySQL and ELK Stack will remain running"
    $confirm = Read-Host "Continue? (yes/no)"
    
    if ($confirm -ne "yes") {
        Print-Warning "Operation cancelled"
        return
    }
    
    Print-Info "Deleting Card Authorizer..."
    kubectl delete -f k8s/07-card-authorizer.yaml --ignore-not-found=true -n card-authorizer
    
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Card Authorizer deleted"
        Print-Info "Other services (MySQL, ELK) are still running"
    } else {
        Print-Error "Failed to delete application"
    }
}

# Function to show status
function Show-Status {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "Current Kubernetes Status" -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host ""
    
    # Check if namespace exists
    $namespace = kubectl get namespace card-authorizer 2>$null
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Namespace 'card-authorizer' exists"
        Write-Host ""
        
        # Show pods
        Write-Host "Pods in card-authorizer namespace:" -ForegroundColor Yellow
        kubectl get pods -n card-authorizer
        Write-Host ""
        
        # Show services
        Write-Host "Services:" -ForegroundColor Yellow
        kubectl get svc -n card-authorizer
        Write-Host ""
        
        # Show deployments
        Write-Host "Deployments:" -ForegroundColor Yellow
        kubectl get deployments -n card-authorizer
        Write-Host ""
        
        # Show persistent volumes
        Write-Host "Persistent Volume Claims:" -ForegroundColor Yellow
        kubectl get pvc -n card-authorizer
        Write-Host ""
        
    } else {
        Print-Warning "Namespace 'card-authorizer' does not exist"
        Write-Host ""
    }
    
    # Check Helm releases
    Write-Host "Helm Releases:" -ForegroundColor Yellow
    $helmReleases = helm list -n card-authorizer 2>$null
    if ($helmReleases) {
        helm list -n card-authorizer
    } else {
        Write-Host "  No Helm releases found in card-authorizer namespace"
    }
    Write-Host ""
}

# Function to delete all cluster resources
function Delete-AllCluster {
    Write-Host ""
    Print-Warning "DANGER: This will delete ALL resources in the entire cluster!"
    Write-Host ""
    Write-Host "This includes:" -ForegroundColor Red
    Write-Host "  - All deployments"
    Write-Host "  - All services"
    Write-Host "  - All pods"
    Write-Host "  - All persistent volumes"
    Write-Host "  - All namespaces (except kube-system, default, kube-public)"
    Write-Host ""
    
    $confirm = Read-Host "Type 'DELETE EVERYTHING' to confirm"
    
    if ($confirm -ne "DELETE EVERYTHING") {
        Print-Warning "Operation cancelled"
        return
    }
    
    Print-Info "Deleting all user namespaces..."
    $namespaces = kubectl get namespaces -o jsonpath='{.items[*].metadata.name}' 2>$null
    foreach ($ns in $namespaces -split ' ') {
        if ($ns -notin @('default', 'kube-system', 'kube-public', 'kube-node-lease')) {
            Print-Info "Deleting namespace: $ns"
            kubectl delete namespace $ns --ignore-not-found=true
        }
    }
    
    Print-Status "Cluster cleanup completed"
}

# Function to uninstall Helm release
function Uninstall-HelmRelease {
    Write-Host ""
    $releases = helm list -n card-authorizer --short 2>$null
    
    if (-not $releases) {
        Print-Warning "No Helm releases found in card-authorizer namespace"
        return
    }
    
    Write-Host "Helm releases in card-authorizer namespace:" -ForegroundColor Yellow
    helm list -n card-authorizer
    Write-Host ""
    
    $releaseName = Read-Host "Enter release name to uninstall (or 'cancel')"
    
    if ($releaseName -eq "cancel" -or $releaseName -eq "") {
        Print-Warning "Operation cancelled"
        return
    }
    
    Print-Info "Uninstalling Helm release: $releaseName..."
    helm uninstall $releaseName -n card-authorizer
    
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Helm release uninstalled"
    } else {
        Print-Error "Failed to uninstall Helm release"
    }
}

# Main loop
$running = $true
while ($running) {
    Show-Menu
    $choice = Read-Host "Enter your choice (1-7)"
    
    switch ($choice) {
        "1" {
            Delete-Namespace -Namespace "card-authorizer"
            Write-Host ""
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "2" {
            Delete-Components
            Write-Host ""
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "3" {
            Delete-Application
            Write-Host ""
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "4" {
            Show-Status
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "5" {
            Delete-AllCluster
            Write-Host ""
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "6" {
            Uninstall-HelmRelease
            Write-Host ""
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "7" {
            Write-Host ""
            Print-Info "Exiting..."
            $running = $false
        }
        
        default {
            Print-Error "Invalid choice. Please enter 1-7."
            Write-Host ""
            Start-Sleep -Seconds 2
        }
    }
    
    if ($running) {
        Clear-Host
    }
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "Cleanup Script Finished" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""

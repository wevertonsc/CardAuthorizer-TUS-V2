# ===================================
# TUS - Technology University Shannon - Athlone
# Container Design and Deployment - (AL_KCNCM_9_1) 29433
# ===================================
# Candidate: Weverton de Souza Castanho
# Email: wevertonsc@gmail.com
# Date: 31.DECEMBER.2025
# ===================================

# Card Authorizer - Docker Swarm Deploy Script (PowerShell)
# ===================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Card Authorizer - Docker Swarm Deployment" -ForegroundColor Cyan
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

# Check if Docker is installed
try {
    $null = Get-Command docker -ErrorAction Stop
    Print-Status "Docker is installed"
} catch {
    Print-Error "Docker is not installed. Please install Docker first."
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

# Check if running as manager or init swarm
try {
    $null = docker node ls 2>$null
    Print-Status "Docker Swarm already initialized"
} catch {
    Print-Warning "Docker Swarm not initialized. Initializing now..."
    docker swarm init
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Docker Swarm initialized"
    } else {
        Print-Error "Failed to initialize Docker Swarm"
        exit 1
    }
}

# Build Card Authorizer image if not exists
Print-Info "Checking Card Authorizer image..."
$dockerImages = docker images --format "{{.Repository}}" 2>$null
if ($dockerImages -notcontains "card-authorizer") {
    Print-Warning "Card Authorizer image not found. Building now..."
    docker build -t card-authorizer:latest .
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Card Authorizer image built"
    } else {
        Print-Error "Failed to build Card Authorizer image"
        exit 1
    }
} else {
    Print-Status "Card Authorizer image found"
    $rebuild = Read-Host "Rebuild image? (y/n)"
    if ($rebuild -eq "y") {
        docker build -t card-authorizer:latest .
        if ($LASTEXITCODE -eq 0) {
            Print-Status "Card Authorizer image rebuilt"
        } else {
            Print-Error "Failed to rebuild Card Authorizer image"
            exit 1
        }
    }
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Creating Secrets and Configs..." -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Create secrets
Print-Info "Creating secrets..."

# MySQL root password
$existingSecrets = docker secret ls --format "{{.Name}}" 2>$null
if ($existingSecrets -contains "mysql_root_password") {
    Print-Warning "Secret 'mysql_root_password' already exists, skipping..."
} else {
    "[password]" | docker secret create mysql_root_password -
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Secret 'mysql_root_password' created"
    } else {
        Print-Error "Failed to create secret 'mysql_root_password'"
        exit 1
    }
}

# MySQL password
if ($existingSecrets -contains "mysql_password") {
    Print-Warning "Secret 'mysql_password' already exists, skipping..."
} else {
    "[password]" | docker secret create mysql_password -
    if ($LASTEXITCODE -eq 0) {
        Print-Status "Secret 'mysql_password' created"
    } else {
        Print-Error "Failed to create secret 'mysql_password'"
        exit 1
    }
}

# Create configs
Print-Info "Creating configs..."

# MySQL init script
$existingConfigs = docker config ls --format "{{.Name}}" 2>$null
if ($existingConfigs -contains "mysql-init") {
    Print-Warning "Config 'mysql-init' already exists, skipping..."
} else {
    if (Test-Path "mysql_init_database.sql") {
        docker config create mysql-init mysql_init_database.sql
        if ($LASTEXITCODE -eq 0) {
            Print-Status "Config 'mysql-init' created"
        } else {
            Print-Error "Failed to create config 'mysql-init'"
            exit 1
        }
    } else {
        Print-Error "File 'mysql_init_database.sql' not found!"
        exit 1
    }
}

# Logstash pipeline config
if ($existingConfigs -contains "logstash-pipeline") {
    Print-Warning "Config 'logstash-pipeline' already exists, skipping..."
} else {
    if (Test-Path "logstash/logstash.conf") {
        docker config create logstash-pipeline logstash/logstash.conf
        if ($LASTEXITCODE -eq 0) {
            Print-Status "Config 'logstash-pipeline' created"
        } else {
            Print-Error "Failed to create config 'logstash-pipeline'"
            exit 1
        }
    } else {
        Print-Error "File 'logstash/logstash.conf' not found!"
        exit 1
    }
}

# Logstash yml config
if ($existingConfigs -contains "logstash-config") {
    Print-Warning "Config 'logstash-config' already exists, skipping..."
} else {
    if (Test-Path "logstash/logstash.yml") {
        docker config create logstash-config logstash/logstash.yml
        if ($LASTEXITCODE -eq 0) {
            Print-Status "Config 'logstash-config' created"
        } else {
            Print-Error "Failed to create config 'logstash-config'"
            exit 1
        }
    } else {
        Print-Error "File 'logstash/logstash.yml' not found!"
        exit 1
    }
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Deploying Stack..." -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if stack file exists
if (-not (Test-Path "docker-swarm-stack.yml")) {
    Print-Error "File 'docker-swarm-stack.yml' not found!"
    exit 1
}

# Deploy stack
docker stack deploy -c docker-swarm-stack.yml card-authorizer
if ($LASTEXITCODE -eq 0) {
    Print-Status "Stack deployed successfully"
} else {
    Print-Error "Failed to deploy stack"
    exit 1
}

Write-Host ""
Print-Info "Waiting for services to start (30 seconds)..."
Start-Sleep -Seconds 30

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Stack Status" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Show services
Write-Host "Services:" -ForegroundColor Yellow
docker stack services card-authorizer

Write-Host ""
Write-Host "Tasks:" -ForegroundColor Yellow
docker stack ps card-authorizer --no-trunc

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""

# Get node IP
$nodeInfo = docker node inspect self --format '{{.Status.Addr}}' 2>$null
if ($nodeInfo) {
    $NODE_IP = $nodeInfo
} else {
    # Fallback to localhost
    $NODE_IP = "localhost"
}

Write-Host "Access Information:" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Card Authorizer API:" -ForegroundColor Yellow
Write-Host "    - http://$NODE_IP:8080"
Write-Host "    - Health: http://$NODE_IP:8080/actuator/health"
Write-Host ""
Write-Host "  Kibana Dashboard:" -ForegroundColor Yellow
Write-Host "    - http://$NODE_IP:5601"
Write-Host ""
Write-Host "  Elasticsearch:" -ForegroundColor Yellow
Write-Host "    - http://$NODE_IP:9200"
Write-Host ""
Write-Host "  Swarm Visualizer:" -ForegroundColor Yellow
Write-Host "    - http://$NODE_IP:8081"
Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

Print-Status "Deployment completed successfully!"
Write-Host ""
Write-Host "Useful commands:" -ForegroundColor Yellow
Write-Host "  - View services: docker stack services card-authorizer"
Write-Host "  - View tasks: docker stack ps card-authorizer"
Write-Host "  - View logs: docker service logs -f card-authorizer_card-authorizer"
Write-Host "  - Scale app: docker service scale card-authorizer_card-authorizer=5"
Write-Host "  - Remove stack: docker stack rm card-authorizer"
Write-Host ""
Write-Host "Quick tests:" -ForegroundColor Yellow
Write-Host "  - Test API: Invoke-WebRequest http://$NODE_IP:8080/actuator/health -UseBasicParsing"
Write-Host "  - Open API: Start-Process http://$NODE_IP:8080"
Write-Host "  - Open Kibana: Start-Process http://$NODE_IP:5601"
Write-Host ""

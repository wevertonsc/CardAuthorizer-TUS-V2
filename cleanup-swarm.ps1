#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
#| TUS - Technology University Shannon - Athlone            |
#| Container Design and Deployment - (AL_KCNCM_9_1) 29433	  |
#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
#| Candidate: Weverton de Souza Castanho		                |
#| Email: wevertonsc@gmail.com				                      |
#| Data: 31.DECEMBER.2025					                          |
#+- - -

$ErrorActionPreference = "Continue"

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Docker Swarm Cleanup Script" -ForegroundColor Cyan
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
} catch {
    Print-Error "Docker is not installed."
    exit 1
}

# Show menu
function Show-Menu {
    Write-Host "What would you like to do?" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Remove card-authorizer stack only (keep Swarm active)" -ForegroundColor Cyan
    Write-Host "2. Disable Docker Swarm completely" -ForegroundColor Cyan
    Write-Host "3. Full cleanup (remove stack + disable Swarm + clean system)" -ForegroundColor Cyan
    Write-Host "4. View current status" -ForegroundColor Cyan
    Write-Host "5. Exit" -ForegroundColor Cyan
    Write-Host ""
}

# Function to remove stack
function Remove-Stack {
    param([string]$StackName = "card-authorizer")
    
    Print-Info "Removing stack: $StackName..."
    
    $stacks = docker stack ls --format "{{.Name}}" 2>$null
    if ($stacks -contains $StackName) {
        docker stack rm $StackName
        if ($LASTEXITCODE -eq 0) {
            Print-Status "Stack '$StackName' removed"
            Print-Info "Waiting for cleanup (10 seconds)..."
            Start-Sleep -Seconds 10
        } else {
            Print-Error "Failed to remove stack '$StackName'"
            return $false
        }
    } else {
        Print-Warning "Stack '$StackName' not found"
    }
    
    return $true
}

# Function to leave swarm
function Leave-Swarm {
    Print-Info "Disabling Docker Swarm..."
    
    try {
        $null = docker node ls 2>$null
        # Swarm is active
        docker swarm leave --force 2>$null
        if ($LASTEXITCODE -eq 0) {
            Print-Status "Docker Swarm disabled"
        } else {
            Print-Error "Failed to disable Docker Swarm"
            return $false
        }
    } catch {
        Print-Warning "Docker Swarm is not active"
    }
    
    return $true
}

# Function to clean system
function Clean-System {
    Print-Info "Cleaning Docker system..."
    
    Write-Host ""
    Write-Host "This will remove:" -ForegroundColor Yellow
    Write-Host "  - All stopped containers"
    Write-Host "  - All unused networks"
    Write-Host "  - All unused images"
    Write-Host "  - All unused volumes"
    Write-Host ""
    
    $confirm = Read-Host "Are you sure? (yes/no)"
    if ($confirm -eq "yes") {
        docker system prune -a --volumes -f
        if ($LASTEXITCODE -eq 0) {
            Print-Status "System cleaned"
        } else {
            Print-Error "Failed to clean system"
            return $false
        }
    } else {
        Print-Warning "System cleanup cancelled"
    }
    
    return $true
}

# Function to show status
function Show-Status {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "Current Status" -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host ""
    
    # Check Swarm status
    try {
        $null = docker node ls 2>$null
        Print-Status "Docker Swarm is ACTIVE"
        Write-Host ""
        
        # Show nodes
        Write-Host "Swarm Nodes:" -ForegroundColor Yellow
        docker node ls
        Write-Host ""
        
        # Show stacks
        Write-Host "Active Stacks:" -ForegroundColor Yellow
        docker stack ls
        Write-Host ""
        
        # Show services
        $services = docker service ls --format "{{.Name}}" 2>$null
        if ($services) {
            Write-Host "Active Services:" -ForegroundColor Yellow
            docker service ls
            Write-Host ""
        } else {
            Print-Info "No active services"
            Write-Host ""
        }
        
    } catch {
        Print-Warning "Docker Swarm is NOT active"
        Write-Host ""
    }
    
    # Show containers
    Write-Host "Running Containers:" -ForegroundColor Yellow
    docker ps
    Write-Host ""
    
    # Show images
    Write-Host "Docker Images:" -ForegroundColor Yellow
    docker images
    Write-Host ""
}

# Main loop
$running = $true
while ($running) {
    Show-Menu
    $choice = Read-Host "Enter your choice (1-5)"
    
    switch ($choice) {
        "1" {
            Write-Host ""
            Write-Host "======================================" -ForegroundColor Cyan
            Write-Host "Option 1: Remove Stack Only" -ForegroundColor Cyan
            Write-Host "======================================" -ForegroundColor Cyan
            Write-Host ""
            
            $success = Remove-Stack -StackName "card-authorizer"
            
            if ($success) {
                Write-Host ""
                Print-Status "Stack removed successfully!"
                Print-Info "Docker Swarm is still active"
                Write-Host ""
            }
            
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "2" {
            Write-Host ""
            Write-Host "======================================" -ForegroundColor Cyan
            Write-Host "Option 2: Disable Docker Swarm" -ForegroundColor Cyan
            Write-Host "======================================" -ForegroundColor Cyan
            Write-Host ""
            
            Print-Warning "This will remove ALL stacks and disable Swarm mode"
            $confirm = Read-Host "Continue? (yes/no)"
            
            if ($confirm -eq "yes") {
                # Remove all stacks first
                $stacks = docker stack ls --format "{{.Name}}" 2>$null
                foreach ($stack in $stacks) {
                    Remove-Stack -StackName $stack
                }
                
                # Leave swarm
                $success = Leave-Swarm
                
                if ($success) {
                    Write-Host ""
                    Print-Status "Docker Swarm disabled successfully!"
                    Write-Host ""
                }
            } else {
                Print-Warning "Operation cancelled"
            }
            
            Write-Host ""
            Write-Host "Press any key to continue..."
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
        
        "3" {
            Write-Host ""
            Write-Host "======================================" -ForegroundColor Cyan
            Write-Host "Option 3: Full Cleanup" -ForegroundColor Cyan
            Write-Host "======================================" -ForegroundColor Cyan
            Write-Host ""
            
            Print-Warning "This will:"
            Write-Host "  1. Remove all stacks"
            Write-Host "  2. Disable Docker Swarm"
            Write-Host "  3. Clean Docker system (containers, images, volumes)"
            Write-Host ""
            
            $confirm = Read-Host "Continue? (yes/no)"
            
            if ($confirm -eq "yes") {
                # Step 1: Remove all stacks
                Print-Info "Step 1/3: Removing stacks..."
                $stacks = docker stack ls --format "{{.Name}}" 2>$null
                foreach ($stack in $stacks) {
                    Remove-Stack -StackName $stack
                }
                
                # Step 2: Leave swarm
                Print-Info "Step 2/3: Disabling Swarm..."
                Leave-Swarm
                
                # Step 3: Clean system
                Print-Info "Step 3/3: Cleaning system..."
                Clean-System
                
                Write-Host ""
                Print-Status "Full cleanup completed!"
                Write-Host ""
            } else {
                Print-Warning "Operation cancelled"
            }
            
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
            Write-Host ""
            Print-Info "Exiting..."
            $running = $false
        }
        
        default {
            Print-Error "Invalid choice. Please enter 1-5."
            Write-Host ""
            Start-Sleep -Seconds 2
        }
    }
    
    Clear-Host
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "Cleanup Script Finished" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""

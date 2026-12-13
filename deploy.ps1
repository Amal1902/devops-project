$ErrorActionPreference = "Stop"

# Ga naar de projectmap
Set-Location $PSScriptRoot

Write-Host "=== DevOps deployment gestart ==="

# Haal de nieuwste code op
Write-Host "[1/3] GitHub-code ophalen..."
git pull origin main

if ($LASTEXITCODE -ne 0) {
    throw "Git pull mislukt."
}

# Controleer Docker Compose
Write-Host "[2/3] Docker Compose controleren..."
docker compose config -q

if ($LASTEXITCODE -ne 0) {
    throw "Docker Compose configuratie is ongeldig."
}

# Bouw en start de containers
Write-Host "[3/3] Containers bouwen en starten..."
docker compose up -d --build

if ($LASTEXITCODE -ne 0) {
    throw "Deployment mislukt."
}

Write-Host "=== Deployment succesvol afgerond ==="

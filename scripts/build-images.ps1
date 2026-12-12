# Construit les 6 images Docker. Usage : .\scripts\build-images.ps1 [-DockerHubUser monuser] [-Tag 1.0]
param([string]$DockerHubUser = "", [string]$Tag = "1.0")
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$services = "discovery-service","config-service","catalogue-service","commande-service","paiement-service","gateway-service"
foreach ($s in $services) {
    Write-Host ">>> docker build ${s}:$Tag"
    docker build -t "${s}:$Tag" ".\$s"
    if ($LASTEXITCODE -ne 0) { throw "Echec du build de $s" }
    if ($DockerHubUser) { docker tag "${s}:$Tag" "$DockerHubUser/${s}:$Tag" }
}
docker images | Select-String "discovery-service|config-service|catalogue-service|commande-service|paiement-service|gateway-service"

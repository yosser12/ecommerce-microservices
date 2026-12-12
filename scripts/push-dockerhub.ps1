# Publie les 6 images sur Docker Hub. Prérequis : docker login
# Usage : .\scripts\push-dockerhub.ps1 -DockerHubUser monuser [-Tag 1.0]
param([Parameter(Mandatory = $true)][string]$DockerHubUser, [string]$Tag = "1.0")
$ErrorActionPreference = "Stop"
$services = "discovery-service","config-service","catalogue-service","commande-service","paiement-service","gateway-service"
foreach ($s in $services) {
    docker tag "${s}:$Tag" "$DockerHubUser/${s}:$Tag"
    docker tag "${s}:$Tag" "$DockerHubUser/${s}:latest"
    docker push "$DockerHubUser/${s}:$Tag"
    docker push "$DockerHubUser/${s}:latest"
}
Write-Host "Images publiées : https://hub.docker.com/u/$DockerHubUser"

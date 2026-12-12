# Charge les images locales dans le runtime de Minikube (Phase 5 du TD2)
param([string]$Tag = "1.0")
$services = "discovery-service","config-service","catalogue-service","commande-service","paiement-service","gateway-service"
foreach ($s in $services) {
    Write-Host ">>> minikube image load ${s}:$Tag"
    minikube image load "${s}:$Tag"
}
minikube image ls | Select-String "service"

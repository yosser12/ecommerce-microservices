# Remplace les images locales par les images Docker Hub dans les manifests k8s/.
# Usage : .\scripts\k8s-use-dockerhub.ps1 -DockerHubUser monuser
param([Parameter(Mandatory = $true)][string]$DockerHubUser)
$services = "discovery-service","config-service","catalogue-service","commande-service","paiement-service","gateway-service"
foreach ($s in $services) {
    Get-ChildItem (Join-Path $PSScriptRoot "..\k8s\*-$s.yaml") | ForEach-Object {
        $c = Get-Content $_.FullName -Raw
        $c = $c -replace "image: ([^/\s]+/)?${s}:", "image: $DockerHubUser/${s}:"
        $c = $c -replace "imagePullPolicy: IfNotPresent.*", "imagePullPolicy: Always"
        Set-Content -Path $_.FullName -Value $c -NoNewline
    }
}
Select-String -Path (Join-Path $PSScriptRoot "..\k8s\*-service.yaml") -Pattern "image:"

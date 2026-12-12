# Teste les 3 routes de la Gateway. Usage : .\scripts\test-api.ps1 [-Base http://localhost:9000]
param([string]$Base = "http://localhost:9000")
$json = "application/json"
Write-Host "== Création d'un produit"
Invoke-RestMethod -Method Post -Uri "$Base/api/v1/produits" -ContentType $json `
  -Body '{"nom":"Clavier","description":"Clavier mecanique","prix":49.9,"quantiteStock":100}' | ConvertTo-Json
Write-Host "== Liste des produits"
Invoke-RestMethod "$Base/api/v1/produits" | ConvertTo-Json
Write-Host "== Création d'une commande (Feign commande -> catalogue)"
Invoke-RestMethod -Method Post -Uri "$Base/api/v1/commandes" -ContentType $json `
  -Body '{"lignes":[{"produitId":1,"quantite":2}]}' | ConvertTo-Json -Depth 5
Write-Host "== Liste des commandes"
Invoke-RestMethod "$Base/api/v1/commandes" | ConvertTo-Json -Depth 5
Write-Host "== Paiement de la commande 1 (Feign paiement -> commande)"
Invoke-RestMethod -Method Post -Uri "$Base/api/v1/paiements" -ContentType $json `
  -Body '{"commandeId":1,"modePaiement":"CARTE_BANCAIRE"}' | ConvertTo-Json
Write-Host "== Liste des paiements"
Invoke-RestMethod "$Base/api/v1/paiements" | ConvertTo-Json

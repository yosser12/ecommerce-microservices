# TD1 section 14 : exécution individuelle des conteneurs sur un réseau Docker dédié (sans Compose)
# Usage : .\scripts\run-individual.ps1      Arrêt : .\scripts\run-individual.ps1 -Stop
param([switch]$Stop)
$net = "ecommerce-net"
$all = "gateway-service","paiement-service","commande-service","catalogue-service","config-service","discovery-service","paiement-db","commande-db","catalogue-db"
if ($Stop) { docker rm -f $all 2>$null; return }
docker network inspect $net *> $null; if ($LASTEXITCODE -ne 0) { docker network create $net }
foreach ($d in @(@("catalogue-db","catalogue_db"), @("commande-db","commande_db"), @("paiement-db","paiement_db"))) {
    docker run -d --name $d[0] --network $net -e POSTGRES_DB=$($d[1]) -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres -v "$($d[0])-data:/var/lib/postgresql/data" postgres:17-alpine
}
# 1) Infrastructure
docker run -d --name discovery-service --network $net -p 8761:8761 discovery-service:1.0
docker run -d --name config-service --network $net -p 8888:8888 config-service:1.0
Write-Host "Attente d'Eureka..."
do { Start-Sleep 3; try { $ok = (Invoke-WebRequest -UseBasicParsing http://localhost:8761/actuator/health).StatusCode -eq 200 } catch { $ok = $false } } until ($ok)
$common = @("-e","EUREKA_URL=http://discovery-service:8761/eureka/","-e","CONFIG_SERVER_URL=http://config-service:8888","-e","DB_USER=postgres","-e","DB_PASSWORD=postgres")
# 2) Services métier
docker run -d --name catalogue-service --network $net -p 8081:8081 @common -e DB_URL=jdbc:postgresql://catalogue-db:5432/catalogue_db catalogue-service:1.0
docker run -d --name commande-service --network $net -p 8082:8082 @common -e DB_URL=jdbc:postgresql://commande-db:5432/commande_db commande-service:1.0
docker run -d --name paiement-service --network $net -p 8083:8083 @common -e DB_URL=jdbc:postgresql://paiement-db:5432/paiement_db paiement-service:1.0
# 3) Gateway
docker run -d --name gateway-service --network $net -p 9000:9000 -e EUREKA_URL=http://discovery-service:8761/eureka/ -e CONFIG_SERVER_URL=http://config-service:8888 gateway-service:1.0
docker ps

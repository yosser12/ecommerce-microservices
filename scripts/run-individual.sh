#!/usr/bin/env bash
# TD1 section 14 : exécution individuelle des conteneurs sur un réseau Docker dédié (sans Compose)
# Usage : ./scripts/run-individual.sh      Arrêt : ./scripts/run-individual.sh stop
set -euo pipefail
NET=ecommerce-net
ALL="gateway-service paiement-service commande-service catalogue-service config-service discovery-service paiement-db commande-db catalogue-db"
if [ "${1:-}" = "stop" ]; then docker rm -f $ALL 2>/dev/null || true; exit 0; fi
docker network inspect $NET >/dev/null 2>&1 || docker network create $NET
db() { docker run -d --name "$1" --network $NET -e POSTGRES_DB="$2" -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres -v "$1-data:/var/lib/postgresql/data" postgres:17-alpine; }
db catalogue-db catalogue_db; db commande-db commande_db; db paiement-db paiement_db
# 1) Infrastructure
docker run -d --name discovery-service --network $NET -p 8761:8761 discovery-service:1.0
docker run -d --name config-service --network $NET -p 8888:8888 config-service:1.0
echo "Attente d'Eureka..."; until curl -fs http://localhost:8761/actuator/health >/dev/null; do sleep 3; done
COMMON="-e EUREKA_URL=http://discovery-service:8761/eureka/ -e CONFIG_SERVER_URL=http://config-service:8888 -e DB_USER=postgres -e DB_PASSWORD=postgres"
# 2) Services métier (localhost désignerait le conteneur lui-même : on utilise les noms DNS du réseau)
docker run -d --name catalogue-service --network $NET -p 8081:8081 $COMMON -e DB_URL=jdbc:postgresql://catalogue-db:5432/catalogue_db catalogue-service:1.0
docker run -d --name commande-service --network $NET -p 8082:8082 $COMMON -e DB_URL=jdbc:postgresql://commande-db:5432/commande_db commande-service:1.0
docker run -d --name paiement-service --network $NET -p 8083:8083 $COMMON -e DB_URL=jdbc:postgresql://paiement-db:5432/paiement_db paiement-service:1.0
# 3) Gateway
docker run -d --name gateway-service --network $NET -p 9000:9000 -e EUREKA_URL=http://discovery-service:8761/eureka/ -e CONFIG_SERVER_URL=http://config-service:8888 gateway-service:1.0
docker ps

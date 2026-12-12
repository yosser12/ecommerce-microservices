#!/usr/bin/env bash
# Construit les 6 images Docker. Usage : ./scripts/build-images.sh [utilisateur-dockerhub] [tag]
set -euo pipefail
USER_HUB="${1:-}"
TAG="${2:-1.0}"
cd "$(dirname "$0")/.."
for s in discovery-service config-service catalogue-service commande-service paiement-service gateway-service; do
  echo ">>> docker build $s:$TAG"
  docker build -t "$s:$TAG" "./$s"
  if [ -n "$USER_HUB" ]; then docker tag "$s:$TAG" "$USER_HUB/$s:$TAG"; fi
done
docker images | grep -E "discovery-service|config-service|catalogue-service|commande-service|paiement-service|gateway-service"

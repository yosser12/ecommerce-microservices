#!/usr/bin/env bash
# Charge les images locales dans le runtime de Minikube (Phase 5 du TD2)
set -euo pipefail
TAG="${1:-1.0}"
for s in discovery-service config-service catalogue-service commande-service paiement-service gateway-service; do
  echo ">>> minikube image load $s:$TAG"
  minikube image load "$s:$TAG"
done
minikube image ls | grep -E "service"

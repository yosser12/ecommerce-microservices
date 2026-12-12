#!/usr/bin/env bash
# Publie les 6 images sur Docker Hub. Prérequis : docker login
# Usage : ./scripts/push-dockerhub.sh <utilisateur-dockerhub> [tag]
set -euo pipefail
USER_HUB="${1:?Usage : indiquer votre utilisateur Docker Hub}"
TAG="${2:-1.0}"
for s in discovery-service config-service catalogue-service commande-service paiement-service gateway-service; do
  docker tag "$s:$TAG" "$USER_HUB/$s:$TAG"
  docker tag "$s:$TAG" "$USER_HUB/$s:latest"
  docker push "$USER_HUB/$s:$TAG"
  docker push "$USER_HUB/$s:latest"
done
echo "Images publiées : https://hub.docker.com/u/$USER_HUB"

#!/usr/bin/env bash
# Remplace les images locales (catalogue-service:1.0) par les images Docker Hub (user/catalogue-service:1.0)
# dans les manifests k8s/. Usage : ./scripts/k8s-use-dockerhub.sh <utilisateur-dockerhub>
set -euo pipefail
USER_HUB="${1:?Usage : indiquer votre utilisateur Docker Hub}"
cd "$(dirname "$0")/../k8s"
for s in discovery-service config-service catalogue-service commande-service paiement-service gateway-service; do
  sed -i.bak -E "s#image: ([^/ ]+/)?$s:#image: $USER_HUB/$s:#; s#imagePullPolicy: IfNotPresent.*#imagePullPolicy: Always#" ./*-"$s".yaml
done
rm -f ./*.bak
grep -n "image:" ./*-service.yaml

#!/usr/bin/env bash
# Teste les 3 routes de la Gateway. Usage : ./scripts/test-api.sh [url-de-base]
# Exemples : http://localhost:9000 (docker compose / port-forward)  |  http://ecommerce.local (Ingress)
set -euo pipefail
BASE="${1:-http://localhost:9000}"
echo "== Création d'un produit"
curl -s -X POST "$BASE/api/v1/produits" -H "Content-Type: application/json" \
  -d '{"nom":"Clavier","description":"Clavier mécanique","prix":49.9,"quantiteStock":100}'; echo
echo "== Liste des produits"
curl -s "$BASE/api/v1/produits"; echo
echo "== Création d'une commande (appel Feign commande -> catalogue)"
curl -s -X POST "$BASE/api/v1/commandes" -H "Content-Type: application/json" \
  -d '{"lignes":[{"produitId":1,"quantite":2}]}'; echo
echo "== Liste des commandes"
curl -s "$BASE/api/v1/commandes"; echo
echo "== Paiement de la commande 1 (appel Feign paiement -> commande)"
curl -s -X POST "$BASE/api/v1/paiements" -H "Content-Type: application/json" \
  -d '{"commandeId":1,"modePaiement":"CARTE_BANCAIRE"}'; echo
echo "== Liste des paiements"
curl -s "$BASE/api/v1/paiements"; echo

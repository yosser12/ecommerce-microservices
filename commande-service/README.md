# commande-service

Service métier **Commande** : création et suivi des commandes. À la création, il interroge le **catalogue** via **OpenFeign** (`CatalogueClient`, résolu par Eureka) pour récupérer le nom et le prix de chaque produit.

| | |
|---|---|
| Port | `8082` |
| Image Docker | `commande-service:1.0` (Docker Hub : `<utilisateur>/commande-service:1.0`) |
| Dépendances | discovery-service, config-service (optionnel), catalogue-service, PostgreSQL `commande_db`. |
| Base de données | PostgreSQL `commande_db` (base dédiée, non partagée) |
| Swagger UI | http://localhost:8082/swagger-ui.html |

## Endpoints

| Méthode | Chemin | Description |
|---|---|---|
| GET | `/api/v1/commandes` | Lister les commandes |
| GET | `/api/v1/commandes/{id}` | Détail d'une commande |
| POST | `/api/v1/commandes` | Créer une commande |
| PATCH | `/api/v1/commandes/{id}/statut?statut=CONFIRMEE` | Changer le statut |
| DELETE | `/api/v1/commandes/{id}` | Supprimer une commande |

Exemple de corps JSON pour le `POST` :

```json
{"lignes":[{"produitId":1,"quantite":2}]}
```

## Variables d'environnement

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `SERVER_PORT` | `8082` | Port HTTP |
| `EUREKA_URL` | `http://localhost:8761/eureka/` | URL du serveur Eureka |
| `CONFIG_SERVER_URL` | `http://localhost:8888` | URL du Config Server |
| `DB_URL` | `jdbc:postgresql://localhost:5434/commande_db` | URL JDBC |
| `DB_USER` | `postgres` | Utilisateur |
| `DB_PASSWORD` | `postgres` | Mot de passe (Secret dans Kubernetes) |

## Build et tests

```bash
./mvnw clean verify          # Windows : .\mvnw.cmd clean verify
```

Les tests sont des tests unitaires : ils ne démarrent ni Eureka ni PostgreSQL.

## Lancer en local (sans Docker)

```bash
./mvnw spring-boot:run
```

Il faut une base PostgreSQL disponible, par exemple : `docker compose up -d commande-db` depuis la racine du dépôt.

## Docker

```bash
docker build -t commande-service:1.0 .
docker run --rm -p 8082:8082 commande-service:1.0
```

Le `Dockerfile` est multi-étapes : une étape `maven:3.9-eclipse-temurin-21` compile le JAR, et l'image finale `eclipse-temurin:21-jre-alpine` ne contient que le JRE et le JAR. Le service s'exécute avec un utilisateur non root.

## Kubernetes

Manifest : [`../k8s/*-commande-service.yaml`](../k8s/) (Deployment + Service ClusterIP, probes `startup`, `readiness` et `liveness` sur `/actuator/health/*`).

```bash
kubectl -n ecommerce get pods -l app=commande-service
kubectl -n ecommerce logs deployment/commande-service
```

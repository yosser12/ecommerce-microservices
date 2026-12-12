# paiement-service

Service métier **Paiement** : enregistre le paiement d'une commande. Il interroge le service **commande** via **OpenFeign** (`CommandeClient`) pour obtenir le montant total.

| | |
|---|---|
| Port | `8083` |
| Image Docker | `paiement-service:1.0` (Docker Hub : `<utilisateur>/paiement-service:1.0`) |
| Dépendances | discovery-service, config-service (optionnel), commande-service, PostgreSQL `paiement_db`. |
| Base de données | PostgreSQL `paiement_db` (base dédiée, non partagée) |
| Swagger UI | http://localhost:8083/swagger-ui.html |

## Endpoints

| Méthode | Chemin | Description |
|---|---|---|
| GET | `/api/v1/paiements` | Lister les paiements |
| GET | `/api/v1/paiements/{id}` | Détail d'un paiement |
| GET | `/api/v1/paiements/commande/{commandeId}` | Paiements d'une commande |
| POST | `/api/v1/paiements` | Payer une commande |
| DELETE | `/api/v1/paiements/{id}` | Supprimer un paiement |

Exemple de corps JSON pour le `POST` :

```json
{"commandeId":1,"modePaiement":"CARTE_BANCAIRE"}
```

## Variables d'environnement

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `SERVER_PORT` | `8083` | Port HTTP |
| `EUREKA_URL` | `http://localhost:8761/eureka/` | URL du serveur Eureka |
| `CONFIG_SERVER_URL` | `http://localhost:8888` | URL du Config Server |
| `DB_URL` | `jdbc:postgresql://localhost:5435/paiement_db` | URL JDBC |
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

Il faut une base PostgreSQL disponible, par exemple : `docker compose up -d paiement-db` depuis la racine du dépôt.

## Docker

```bash
docker build -t paiement-service:1.0 .
docker run --rm -p 8083:8083 paiement-service:1.0
```

Le `Dockerfile` est multi-étapes : une étape `maven:3.9-eclipse-temurin-21` compile le JAR, et l'image finale `eclipse-temurin:21-jre-alpine` ne contient que le JRE et le JAR. Le service s'exécute avec un utilisateur non root.

## Kubernetes

Manifest : [`../k8s/*-paiement-service.yaml`](../k8s/) (Deployment + Service ClusterIP, probes `startup`, `readiness` et `liveness` sur `/actuator/health/*`).

```bash
kubectl -n ecommerce get pods -l app=paiement-service
kubectl -n ecommerce logs deployment/paiement-service
```

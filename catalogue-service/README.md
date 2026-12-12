# catalogue-service

Service métier **Catalogue** : CRUD des produits (nom, description, prix, stock).

| | |
|---|---|
| Port | `8081` |
| Image Docker | `catalogue-service:1.0` (Docker Hub : `<utilisateur>/catalogue-service:1.0`) |
| Dépendances | discovery-service, config-service (optionnel), PostgreSQL `catalogue_db`. |
| Base de données | PostgreSQL `catalogue_db` (base dédiée, non partagée) |
| Swagger UI | http://localhost:8081/swagger-ui.html |

## Endpoints

| Méthode | Chemin | Description |
|---|---|---|
| GET | `/api/v1/produits` | Lister les produits |
| GET | `/api/v1/produits/{id}` | Détail d'un produit (404 si absent) |
| POST | `/api/v1/produits` | Créer un produit |
| PUT | `/api/v1/produits/{id}` | Modifier un produit |
| DELETE | `/api/v1/produits/{id}` | Supprimer un produit |

Exemple de corps JSON pour le `POST` :

```json
{"nom":"Clavier","description":"Clavier mécanique","prix":49.9,"quantiteStock":100}
```

## Variables d'environnement

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `SERVER_PORT` | `8081` | Port HTTP |
| `EUREKA_URL` | `http://localhost:8761/eureka/` | URL du serveur Eureka |
| `CONFIG_SERVER_URL` | `http://localhost:8888` | URL du Config Server |
| `DB_URL` | `jdbc:postgresql://localhost:5433/catalogue_db` | URL JDBC |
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

Il faut une base PostgreSQL disponible, par exemple : `docker compose up -d catalogue-db` depuis la racine du dépôt.

## Docker

```bash
docker build -t catalogue-service:1.0 .
docker run --rm -p 8081:8081 catalogue-service:1.0
```

Le `Dockerfile` est multi-étapes : une étape `maven:3.9-eclipse-temurin-21` compile le JAR, et l'image finale `eclipse-temurin:21-jre-alpine` ne contient que le JRE et le JAR. Le service s'exécute avec un utilisateur non root.

## Kubernetes

Manifest : [`../k8s/*-catalogue-service.yaml`](../k8s/) (Deployment + Service ClusterIP, probes `startup`, `readiness` et `liveness` sur `/actuator/health/*`).

```bash
kubectl -n ecommerce get pods -l app=catalogue-service
kubectl -n ecommerce logs deployment/catalogue-service
```

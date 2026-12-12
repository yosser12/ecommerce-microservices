# gateway-service

**API Gateway** (Spring Cloud Gateway Server MVC) : point d'entrée unique. Elle route chaque préfixe vers le service correspondant en le résolvant via Eureka (`lb://`).

| | |
|---|---|
| Port | `9000` |
| Image Docker | `gateway-service:1.0` (Docker Hub : `<utilisateur>/gateway-service:1.0`) |
| Dépendances | discovery-service, config-service (optionnel), et les 3 services métier. |

## Endpoints

| Méthode | Chemin | Description |
|---|---|---|
| * | `/api/v1/produits/**` | → lb://catalogue-service |
| * | `/api/v1/commandes/**` | → lb://commande-service |
| * | `/api/v1/paiements/**` | → lb://paiement-service |
| GET | `/actuator/health` | État de santé |

## Variables d'environnement

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `SERVER_PORT` | `9000` | Port HTTP |
| `EUREKA_URL` | `http://localhost:8761/eureka/` | URL du serveur Eureka |
| `CONFIG_SERVER_URL` | `http://localhost:8888` | URL du Config Server |

## Build et tests

```bash
./mvnw clean verify          # Windows : .\mvnw.cmd clean verify
```

Les tests sont des tests unitaires : ils ne démarrent ni Eureka ni PostgreSQL.

## Lancer en local (sans Docker)

```bash
./mvnw spring-boot:run
```

## Docker

```bash
docker build -t gateway-service:1.0 .
docker run --rm -p 9000:9000 gateway-service:1.0
```

Le `Dockerfile` est multi-étapes : une étape `maven:3.9-eclipse-temurin-21` compile le JAR, et l'image finale `eclipse-temurin:21-jre-alpine` ne contient que le JRE et le JAR. Le service s'exécute avec un utilisateur non root.

## Kubernetes

Manifest : [`../k8s/*-gateway-service.yaml`](../k8s/) (Deployment + Service ClusterIP, probes `startup`, `readiness` et `liveness` sur `/actuator/health/*`).

```bash
kubectl -n ecommerce get pods -l app=gateway-service
kubectl -n ecommerce logs deployment/gateway-service
```

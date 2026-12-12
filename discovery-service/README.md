# discovery-service

Serveur d'annuaire **Eureka**. Les services métier et la Gateway s'y enregistrent au démarrage ; la Gateway et les clients OpenFeign l'interrogent pour trouver les instances disponibles (`lb://nom-du-service`).

| | |
|---|---|
| Port | `8761` |
| Image Docker | `discovery-service:1.0` (Docker Hub : `<utilisateur>/discovery-service:1.0`) |
| Dépendances | Aucune (premier service à démarrer). |

## Endpoints

| Méthode | Chemin | Description |
|---|---|---|
| GET | `/` | Tableau de bord Eureka (instances enregistrées) |
| GET | `/eureka/apps` | Registre au format XML/JSON |
| GET | `/actuator/health` | État de santé (probes Kubernetes) |

## Variables d'environnement

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `SERVER_PORT` | `8761` | Port HTTP |
| `EUREKA_HOSTNAME` | `localhost` | Nom d'hôte annoncé (discovery-service dans Kubernetes) |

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
docker build -t discovery-service:1.0 .
docker run --rm -p 8761:8761 discovery-service:1.0
```

Le `Dockerfile` est multi-étapes : une étape `maven:3.9-eclipse-temurin-21` compile le JAR, et l'image finale `eclipse-temurin:21-jre-alpine` ne contient que le JRE et le JAR. Le service s'exécute avec un utilisateur non root.

## Kubernetes

Manifest : [`../k8s/*-discovery-service.yaml`](../k8s/) (Deployment + Service ClusterIP, probes `startup`, `readiness` et `liveness` sur `/actuator/health/*`).

```bash
kubectl -n ecommerce get pods -l app=discovery-service
kubectl -n ecommerce logs deployment/discovery-service
```

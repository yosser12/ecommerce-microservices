# config-service

Serveur de **configuration centralisée** Spring Cloud Config, en profil `native`. Les fichiers de configuration sont dans `src/main/resources/configurations/` et embarqués dans l'image : un fichier par application (`catalogue-service.properties`, …) plus `application.properties` partagé.

| | |
|---|---|
| Port | `8888` |
| Image Docker | `config-service:1.0` (Docker Hub : `<utilisateur>/config-service:1.0`) |
| Dépendances | Aucune. |

## Endpoints

| Méthode | Chemin | Description |
|---|---|---|
| GET | `/catalogue-service/default` | Configuration servie au catalogue |
| GET | `/gateway-service/default` | Configuration servie à la Gateway |
| GET | `/actuator/health` | État de santé |

## Variables d'environnement

| Variable | Valeur par défaut | Rôle |
|---|---|---|
| `SERVER_PORT` | `8888` | Port HTTP |
| `CONFIG_SEARCH_LOCATIONS` | `classpath:/configurations/` | Emplacement des fichiers de configuration |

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
docker build -t config-service:1.0 .
docker run --rm -p 8888:8888 config-service:1.0
```

Le `Dockerfile` est multi-étapes : une étape `maven:3.9-eclipse-temurin-21` compile le JAR, et l'image finale `eclipse-temurin:21-jre-alpine` ne contient que le JRE et le JAR. Le service s'exécute avec un utilisateur non root.

## Kubernetes

Manifest : [`../k8s/*-config-service.yaml`](../k8s/) (Deployment + Service ClusterIP, probes `startup`, `readiness` et `liveness` sur `/actuator/health/*`).

```bash
kubectl -n ecommerce get pods -l app=config-service
kubectl -n ecommerce logs deployment/config-service
```

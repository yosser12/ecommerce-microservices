# E-commerce : migration en microservices et déploiement Kubernetes (Minikube)

Mini-projet du cours **Techniques de conteneurisation et micro-services** (Master SSIO).
Point de départ : le projet Maven centralisé [slamalotfi/univ](https://github.com/slamalotfi/univ). Il a été découpé en **six applications Spring Boot indépendantes**, chacune avec son propre `pom.xml`, son `Dockerfile` et sa documentation. L'ensemble est ensuite déployé sur un cluster Kubernetes local (Minikube).

- **Docker Hub :** https://hub.docker.com/u/DOCKERHUB_USER
- **Compte rendu :** voir le CR rendu séparément

## Les six microservices

| Service | Port | Rôle | Base de données | Doc |
|---|---:|---|---|---|
| discovery-service | 8761 | Annuaire Eureka | - | [README](discovery-service/README.md) |
| config-service | 8888 | Spring Cloud Config Server (native) | - | [README](config-service/README.md) |
| catalogue-service | 8081 | Produits (CRUD) | `catalogue_db` | [README](catalogue-service/README.md) |
| commande-service | 8082 | Commandes, appelle le catalogue (Feign) | `commande_db` | [README](commande-service/README.md) |
| paiement-service | 8083 | Paiements, appelle les commandes (Feign) | `paiement_db` | [README](paiement-service/README.md) |
| gateway-service | 9000 | API Gateway, point d'entrée unique | - | [README](gateway-service/README.md) |

## Architecture dans Kubernetes

```mermaid
flowchart LR
    client([Client HTTP]) --> ing[Ingress NGINX<br/>ecommerce.local]
    ing --> gw[gateway-service :9000]
    gw -- /api/v1/produits --> cat[catalogue-service :8081]
    gw -- /api/v1/commandes --> cmd[commande-service :8082]
    gw -- /api/v1/paiements --> pay[paiement-service :8083]
    cmd -- Feign --> cat
    pay -- Feign --> cmd
    cat --> catdb[(catalogue-db<br/>PVC)]
    cmd --> cmddb[(commande-db<br/>PVC)]
    pay --> paydb[(paiement-db<br/>PVC)]
    gw & cat & cmd & pay -. enregistrement / découverte .-> eur[discovery-service<br/>Eureka :8761]
    gw & cat & cmd & pay -. configuration .-> cfg[config-service :8888]
```

Chaque composant correspond à un **Deployment** et à un **Service ClusterIP** dans le namespace `ecommerce`. Les mots de passe PostgreSQL sont dans un **Secret**. Les URL internes (Eureka, Config Server, JDBC) sont dans une **ConfigMap** et utilisent les noms DNS des Services, jamais `localhost`.

## Structure du dépôt

```
.
├── discovery-service/      # chaque service : pom.xml, mvnw, Dockerfile, README.md, src/
├── config-service/
├── catalogue-service/
├── commande-service/
├── paiement-service/
├── gateway-service/
├── k8s/                    # manifests Kubernetes (appliqués dans l'ordre des numéros)
├── scripts/                # build, exécution individuelle, push Docker Hub, Minikube, tests API (.sh et .ps1)
├── docker-compose.yml      # orchestration locale (TD1)
└── .github/workflows/      # pipeline CI/CD GitHub Actions
```

## Prérequis

- JDK 21 et Docker Desktop
- Minikube et kubectl (pour le TD2)
- Maven n'est pas nécessaire : chaque service a son wrapper `mvnw`

## 1. Build et tests

```bash
cd catalogue-service
./mvnw clean verify          # Windows : .\mvnw.cmd clean verify
```

Il faut répéter la commande pour chaque service. Le pipeline GitHub Actions le fait automatiquement à chaque push.

## 2. Docker et Docker Compose (TD1)

```bash
./scripts/build-images.sh                # Windows : .\scripts\build-images.ps1
docker compose up -d                     # 3 PostgreSQL + 6 services
docker compose ps
./scripts/test-api.sh http://localhost:9000
docker compose down                      # ajouter -v pour effacer les données
```

Eureka : http://localhost:8761. Swagger du catalogue : http://localhost:8081/swagger-ui.html.

Pour lancer les conteneurs un par un sur un réseau Docker dédié, sans Compose (TD1, section 14) :

```bash
./scripts/run-individual.sh          # Windows : .\scripts\run-individual.ps1
./scripts/run-individual.sh stop     # Windows : .\scripts\run-individual.ps1 -Stop
```

## 3. Publication sur Docker Hub

```bash
docker login
./scripts/push-dockerhub.sh DOCKERHUB_USER      # Windows : .\scripts\push-dockerhub.ps1 -DockerHubUser DOCKERHUB_USER
```

La publication se fait aussi automatiquement par le pipeline. Il faut pour cela créer les secrets `DOCKERHUB_USERNAME` et `DOCKERHUB_TOKEN` dans GitHub.

## 4. Déploiement Kubernetes avec Minikube (TD2)

```bash
minikube start --driver=docker --cpus=4 --memory=6144
minikube addons enable dashboard
minikube addons enable ingress
minikube addons enable metrics-server

# Images locales -> Minikube (ou bien : ./scripts/k8s-use-dockerhub.sh DOCKERHUB_USER)
./scripts/minikube-load.sh

kubectl apply -f k8s/
kubectl -n ecommerce get pods -w           # attendre que tout soit Running et 1/1 Ready
kubectl -n ecommerce get deploy,svc,pvc,ingress
```

Pour tester par port-forward :

```bash
kubectl -n ecommerce port-forward svc/gateway-service 9000:9000
./scripts/test-api.sh http://localhost:9000
```

Pour tester par Ingress :

```bash
# Linux : ajouter "$(minikube ip) ecommerce.local" dans /etc/hosts
# Windows/macOS (driver docker) : lancer "minikube tunnel" dans un terminal administrateur
#   et ajouter "127.0.0.1 ecommerce.local" dans C:\Windows\System32\drivers\etc\hosts
curl http://ecommerce.local/api/v1/produits
```

### Exploitation

```bash
kubectl -n ecommerce logs deployment/gateway-service
kubectl -n ecommerce describe pod <nom-du-pod>
kubectl -n ecommerce delete pod -l app=catalogue-service         # le Deployment recrée le Pod
kubectl -n ecommerce scale deployment/catalogue-service --replicas=2
kubectl -n ecommerce get events --sort-by=.metadata.creationTimestamp
minikube dashboard
```

### Nettoyage

```bash
kubectl delete -f k8s/          # supprime aussi les PVC (donc les données)
minikube stop
```

Pour garder les données entre deux séances, il faut supprimer uniquement les Deployments et les Services : `kubectl -n ecommerce delete deploy,svc --all`.

## Diagnostic

| Symptôme | Cause probable / solution |
|---|---|
| `ErrImageNeverPull` / `ErrImagePull` | L'image n'est pas dans Minikube : relancer `scripts/minikube-load`, ou passer aux images Docker Hub avec `scripts/k8s-use-dockerhub`. |
| Pod bloqué en `Init:0/3` | Il attend Eureka, le Config Server ou sa base de données : `kubectl -n ecommerce logs <pod> -c wait-catalogue-db`. |
| `OOMKilled` / `CrashLoopBackOff` | Mémoire insuffisante : démarrer Minikube avec `--memory=6144` ou plus. |
| 503 sur la Gateway | Les services ne sont pas encore enregistrés dans Eureka. Attendre environ 30 s et vérifier sur http://localhost:8761 (port-forward). |
| Erreur au démarrage liée à springdoc | Mettre la propriété `springdoc.version` du `pom.xml` à une version compatible avec Spring Boot 4 (3.0.x). |

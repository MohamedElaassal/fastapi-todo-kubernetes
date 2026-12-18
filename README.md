# Todo API

Petite API REST de gestion de tâches construite avec Python et FastAPI. Les données sont conservées en mémoire : elles sont perdues au redémarrage du processus.

## Prérequis

- Python 3.12+ ou Docker
- Pour Kubernetes local : `kubectl` et [kind](https://kind.sigs.k8s.io/) ou [Minikube](https://minikube.sigs.k8s.io/)

## Lancer en local

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements-dev.txt
uvicorn app.main:app --reload
```

L'API est disponible à `http://localhost:8000`; la documentation interactive est sur `/docs`.

```powershell
Invoke-RestMethod -Method Post -Uri http://localhost:8000/tasks `
  -ContentType "application/json" -Body '{"title":"Ma première tâche"}'
Invoke-RestMethod -Uri http://localhost:8000/tasks
```

## Tests

```powershell
pytest -q
```

Le workflow GitHub Actions exécute ces tests et construit l'image Docker sur chaque push vers `main` et chaque pull request.

## Docker

```powershell
docker build -t todo-api:local .
docker run --rm -p 8000:8000 todo-api:local
```

L'image de base est `python:3.12-slim`. L'application s'exécute sous l'utilisateur non-root `app`.

## Déploiement Kubernetes local

Créer le cluster si nécessaire :

```powershell
kind create cluster
# ou : minikube start
```

Construire l'image, la rendre disponible au cluster, puis appliquer le manifeste :

```powershell
docker build -t todo-api:local .
kind load docker-image todo-api:local
# Avec Minikube, remplacez la ligne précédente par : minikube image load todo-api:local
kubectl apply -f k8s/deployment.yaml
kubectl rollout status deployment/todo-api
kubectl port-forward service/todo-api 8000:80
```

Tester dans un autre terminal avec `Invoke-RestMethod http://localhost:8000/health/ready`. Le Deployment définit des sondes de disponibilité et de vivacité, des limites de ressources et un contexte de sécurité renforcé.

## Choix et améliorations possibles

- FastAPI fournit validation d'entrée et documentation OpenAPI avec peu de code.
- Une image Python slim et un utilisateur non-root réduisent la surface d'exécution.
- Le pipeline teste l'application avant de construire l'image ; Kubernetes supervise l'état de l'API.
- Pour aller plus loin : persister les tâches dans PostgreSQL, ajouter authentification et migrations, publier l'image dans un registre avec tags immuables, puis déployer via Helm ou Terraform. Les données en mémoire et l'absence de secrets/configuration externalisée conviennent uniquement à une démonstration.

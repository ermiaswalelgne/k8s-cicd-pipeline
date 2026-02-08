# K8s CI/CD Pipeline

A complete CI/CD setup that builds, tests, and deploys a containerized API to Kubernetes using GitHub Actions.

This is the kind of pipeline I set up for teams that want reliable, automated deployments.

## What's Inside

```
├── app/                    # Spring Boot REST API
│   ├── Dockerfile
│   └── src/
├── k8s/                    # Kubernetes manifests
│   ├── base/               # Shared resources
│   ├── overlays/staging/   # Staging-specific config
│   └── overlays/production/# Production-specific config
├── .github/workflows/      # CI/CD pipeline
│   ├── ci.yml              # Test on every PR
│   └── deploy.yml          # Build & deploy on merge to main
└── scripts/
    └── setup-cluster.sh    # Quick cluster setup guide
```

## How the Pipeline Works

```
  Push to main
       │
       ▼
  ┌──────────┐    ┌──────────┐    ┌──────────────┐    ┌──────────────┐
  │  Lint &   │───▶│  Build   │───▶│  Push Image  │───▶│  Deploy to   │
  │  Test     │    │  Docker  │    │  to Registry │    │  Kubernetes  │
  └──────────┘    └──────────┘    └──────────────┘    └──────────────┘
       │                                                      │
   Fail? Stop.                                    Rolling update, zero downtime
```

**On Pull Request:** Run tests only (no deploy)
**On merge to main:** Full pipeline → build → push → deploy

## Quick Start (Local with Minikube)

```bash
# 1. Start a local cluster
minikube start

# 2. Build the app image locally
eval $(minikube docker-env)
docker build -t app:local ./app

# 3. Deploy to local cluster
kubectl apply -f k8s/base/
kubectl set image deployment/backend-api api=app:local

# 4. Access the API
minikube service backend-api --url
```

## Deploy to a Real Cluster

### Prerequisites
- A Kubernetes cluster (EKS, AKS, GKE, or self-managed)
- A container registry (Docker Hub, GHCR, ECR)
- GitHub repository with these secrets configured

### GitHub Secrets Required

| Secret | Description |
|--------|-------------|
| `REGISTRY_URL` | Container registry (e.g., `ghcr.io/username`) |
| `REGISTRY_USERNAME` | Registry login username |
| `REGISTRY_PASSWORD` | Registry login password/token |
| `KUBE_CONFIG` | Base64-encoded kubeconfig file |

### Setup

```bash
# 1. Encode your kubeconfig
cat ~/.kube/config | base64 | pbcopy  # macOS
cat ~/.kube/config | base64 -w 0      # Linux

# 2. Add as GitHub secret: KUBE_CONFIG

# 3. Push to main — pipeline handles the rest
```

## Kubernetes Architecture

```
┌─────────────────────────────────────────────┐
│              Kubernetes Cluster              │
│                                             │
│  ┌─────────┐   ┌───────────────────────┐    │
│  │ Ingress │──▶│  Service (ClusterIP)  │    │
│  │  :80    │   └───────────┬───────────┘    │
│  └─────────┘               │                │
│                    ┌───────┼───────┐        │
│                    ▼       ▼       ▼        │
│                 ┌─────┐ ┌─────┐ ┌─────┐    │
│                 │Pod 1│ │Pod 2│ │Pod 3│    │
│                 └─────┘ └─────┘ └─────┘    │
│                                             │
│  Horizontal Pod Autoscaler: 2-5 replicas    │
│  Rolling update: maxSurge=1, maxUnavail=0   │
└─────────────────────────────────────────────┘
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | Health & readiness check |
| GET | `/api/tasks` | List tasks |
| POST | `/api/tasks` | Create task |
| PUT | `/api/tasks/{id}` | Update task |
| DELETE | `/api/tasks/{id}` | Delete task |

## Useful Commands

```bash
# Check deployment status
kubectl get pods -l app=backend-api
kubectl rollout status deployment/backend-api

# View logs
kubectl logs -l app=backend-api --tail=50 -f

# Rollback if something goes wrong
kubectl rollout undo deployment/backend-api

# Scale manually
kubectl scale deployment/backend-api --replicas=5

# Check HPA status
kubectl get hpa
```

## Tech Stack

- **API**: Java 17, Spring Boot 3.2
- **Container**: Docker (multi-stage build)
- **Orchestration**: Kubernetes (Deployment, Service, Ingress, HPA, ConfigMap)
- **CI/CD**: GitHub Actions
- **Registry**: GitHub Container Registry (configurable)

## License

MIT

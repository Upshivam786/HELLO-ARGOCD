# Hello World Application with ArgoCD and Argo Rollouts

This project demonstrates a complete CI/CD setup using Kind (Kubernetes in Docker), ArgoCD for GitOps deployments, and Argo Rollouts for progressive rollout strategies.

## Project Structure

```
.
├── app/                          # Hello World Application
│   ├── Dockerfile
│   ├── app.py
│   └── requirements.txt
├── k8s/                          # Kubernetes manifests
│   ├── namespace.yaml
│   ├── deployment.yaml
│   └── service.yaml
├── argocd/                       # ArgoCD Application
│   ├── argocd-app.yaml
│   └── application.yaml
├── rollouts/                     # Argo Rollouts
│   └── rollout.yaml
└── scripts/                      # Setup scripts
    ├── setup-kind.sh
    ├── setup-argocd.sh
    └── setup-rollouts.sh
```

## Prerequisites

- Docker
- Kind
- kubectl
- Helm (for ArgoCD installation)
- Git

## Quick Start

1. **Setup Kind Cluster**
   ```bash
   bash scripts/setup-kind.sh
   ```

2. **Install ArgoCD**
   ```bash
   bash scripts/setup-argocd.sh
   ```

3. **Install Argo Rollouts**
   ```bash
   bash scripts/setup-rollouts.sh
   ```

4. **Deploy Application**
   ```bash
   kubectl apply -f argocd/application.yaml
   ```

5. **Access ArgoCD UI**
   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:443
   ```
   Open: https://localhost:8080

## Features

- ✅ Simple Python Flask Hello World application
- ✅ Docker containerization
- ✅ Kind cluster setup
- ✅ ArgoCD GitOps deployment
- ✅ Argo Rollouts with canary deployment strategy
- ✅ Automated progressive rollouts

## Default Credentials

- **ArgoCD Username**: admin
- **ArgoCD Password**: (retrieve with `kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d`)

## Troubleshooting

See the relevant setup scripts for troubleshooting steps.

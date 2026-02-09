# Quick Reference Guide

## 🚀 Getting Started - 5 Minutes

```bash
# 1. Make scripts executable
chmod +x scripts/*.sh

# 2. Run complete setup
bash scripts/setup-complete.sh
```

## 📋 Individual Scripts

### Setup Scripts

| Script | Purpose |
|--------|---------|
| `setup-kind.sh` | Creates a 3-node Kind cluster |
| `setup-argocd.sh` | Installs ArgoCD via Helm |
| `setup-rollouts.sh` | Installs Argo Rollouts via Helm |
| `build-and-load.sh` | Builds Docker image and loads into cluster |
| `setup-complete.sh` | Runs all setup steps in sequence |

### Management Scripts

| Script | Purpose |
|--------|---------|
| `monitor.sh` | Shows cluster and application status |
| `cleanup.sh` | Safely deletes the Kind cluster |

## 🌐 Access Points

### ArgoCD UI
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# https://localhost:8080
# Username: admin
# Password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Hello World Application
```bash
# Via Port Forward
kubectl port-forward svc/hello-world -n hello-world 5000:80
# http://localhost:5000

# Via NodePort
curl http://localhost:30080

# Via Service DNS (inside cluster)
curl http://hello-world.hello-world.svc.cluster.local
```

### Argo Rollouts Dashboard
```bash
kubectl argo rollouts dashboard
```

## 📦 Project Structure

```
HELLO-ARGOCD/
├── app/                      # Flask application
│   ├── app.py               # Main application code
│   ├── Dockerfile           # Docker image definition
│   └── requirements.txt      # Python dependencies
├── k8s/                      # Kubernetes manifests (standard deployment)
│   ├── namespace.yaml
│   ├── deployment.yaml
│   └── service.yaml
├── rollouts/                 # Argo Rollouts manifests (canary deployment)
│   └── rollout.yaml
├── argocd/                   # ArgoCD application definitions
│   ├── application.yaml      # Standard deployment
│   └── argocd-app.yaml       # Rollouts deployment
├── scripts/                  # Automation scripts
│   ├── setup-kind.sh
│   ├── setup-argocd.sh
│   ├── setup-rollouts.sh
│   ├── build-and-load.sh
│   ├── setup-complete.sh
│   ├── monitor.sh
│   └── cleanup.sh
├── README.md                 # Overview
├── SETUP_GUIDE.md           # Detailed setup guide
├── QUICK_REFERENCE.md       # This file
└── .env.example             # Environment variables template
```

## 🎯 Deployment Options

### Option 1: Standard Kubernetes Deployment (Immediate rollout)
```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

### Option 2: Argo Rollouts with Canary Strategy (Progressive rollout)
```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f rollouts/rollout.yaml

# Monitor
kubectl argo rollouts get rollout hello-world -n hello-world
kubectl argo rollouts watch hello-world -n hello-world
```

### Option 3: ArgoCD GitOps (Automated Git sync)
```bash
# First update the git repo URL in argocd/application.yaml
kubectl apply -f argocd/application.yaml

# Monitor
kubectl get application -n argocd
argocd app get hello-world
```

## 🔄 Update Application

### Build New Version
```bash
# Edit app/app.py
# Change version in the response

# Rebuild image
docker build -t hello-world:2.0 ./app

# Load into Kind
kind load docker-image hello-world:2.0 --name hello-argocd

# Update deployment
kubectl set image deployment/hello-world \
  hello-world=hello-world:2.0 -n hello-world

# Or for rollouts
kubectl set image rollout/hello-world \
  hello-world=hello-world:2.0 -n hello-world
```

## 📊 Monitoring Commands

```bash
# Cluster status
kubectl cluster-info
kubectl get nodes
kubectl top nodes

# Application status
kubectl get all -n hello-world
kubectl top pods -n hello-world
kubectl logs -n hello-world -f <pod-name>

# ArgoCD status
kubectl get pods -n argocd
kubectl logs -n argocd -f <pod-name>

# Argo Rollouts status
kubectl get rollouts -n hello-world
kubectl argo rollouts get rollout hello-world -n hello-world
```

## 🐛 Troubleshooting

### Check if everything is running
```bash
bash scripts/monitor.sh
```

### View detailed pod information
```bash
kubectl describe pod -n hello-world <pod-name>
kubectl logs -n hello-world <pod-name>
```

### Rebuild and reload image
```bash
docker build -t hello-world:1.0 ./app
kind load docker-image hello-world:1.0 --name hello-argocd
```

### Force sync in ArgoCD
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
argocd login localhost:8080
argocd app sync hello-world --force
```

### Abort stuck rollout
```bash
kubectl argo rollouts abort rollout hello-world -n hello-world
```

## 🧹 Cleanup

```bash
# Safe cleanup with confirmation
bash scripts/cleanup.sh

# Or delete specific resources
kubectl delete namespace hello-world
kubectl delete namespace argocd
kubectl delete namespace argo-rollouts

# Or delete entire cluster
kind delete cluster --name hello-argocd
```

## 📚 Key Concepts

### Kind (Kubernetes in Docker)
- Runs Kubernetes clusters inside Docker containers
- Perfect for local development and testing
- No VM overhead

### ArgoCD
- GitOps tool for continuous deployment
- Declarative and version-controlled infrastructure
- Automatic sync from Git repository

### Argo Rollouts
- Progressive deployment controller
- Supports canary, blue-green, and other strategies
- Automated rollback on failure

### Canary Deployment (Used in this setup)
1. 20% traffic → canary version, 80% → stable (5 min pause)
2. 50% traffic → canary version, 50% → stable (5 min pause)
3. 100% traffic → canary version (full rollout)

## 🔗 Useful Resources

- [Kind Documentation](https://kind.sigs.k8s.io/)
- [ArgoCD Documentation](https://argoproj.github.io/argo-cd/)
- [Argo Rollouts Documentation](https://argoproj.github.io/argo-rollouts/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

---

**Version**: 1.0  
**Last Updated**: February 9, 2026

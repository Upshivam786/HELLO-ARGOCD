# 📚 Documentation Index

## 🎯 Start Here First

### **[START_HERE.md](START_HERE.md)** ⭐ READ THIS FIRST
- Quick overview
- Three setup options
- What you have
- Next steps

## 📖 Documentation Files

### **[README.md](README.md)**
- Project overview
- Features summary
- Quick start introduction
- Default credentials

### **[SETUP_GUIDE.md](SETUP_GUIDE.md)**
- Complete step-by-step setup
- Architecture diagrams
- All deployment strategies
- Comprehensive troubleshooting
- Monitoring commands
- Additional resources

### **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)**
- Command reference
- Quick access points
- Common tasks
- Deployment options
- Troubleshooting tips
- Key concepts

## 🛠️ Setup Scripts

| Script | Purpose | Command |
|--------|---------|---------|
| `setup-kind.sh` | Create Kind cluster | `bash scripts/setup-kind.sh` |
| `setup-argocd.sh` | Install ArgoCD | `bash scripts/setup-argocd.sh` |
| `setup-rollouts.sh` | Install Argo Rollouts | `bash scripts/setup-rollouts.sh` |
| `build-and-load.sh` | Build and load Docker image | `bash scripts/build-and-load.sh` |
| `setup-complete.sh` | Run all steps | `bash scripts/setup-complete.sh` |
| `monitor.sh` | Check cluster status | `bash scripts/monitor.sh` |
| `cleanup.sh` | Delete cluster | `bash scripts/cleanup.sh` |

Or use Makefile: `make help`

## 📁 Application Files

### Application Source
- `app/app.py` - Flask application with `/` and `/health` endpoints
- `app/Dockerfile` - Docker image definition
- `app/requirements.txt` - Python dependencies

### Kubernetes Manifests (Standard Deployment)
- `k8s/namespace.yaml` - Creates `hello-world` namespace
- `k8s/deployment.yaml` - 3-replica deployment
- `k8s/service.yaml` - ClusterIP and NodePort services

### Argo Rollouts (Canary Deployment)
- `rollouts/rollout.yaml` - Canary rollout with traffic shifting strategy

### ArgoCD (GitOps)
- `argocd/application.yaml` - Standard deployment via ArgoCD
- `argocd/argocd-app.yaml` - Rollouts deployment via ArgoCD

## 🚀 Quick Commands

```bash
# Complete setup (recommended)
bash scripts/setup-complete.sh

# Or using Make
make setup

# View status
make monitor

# Access applications
make app-ui        # http://localhost:5000
make argocd-ui     # https://localhost:8080

# View logs
make logs

# Cleanup
make clean
```

## 🎯 What Each Component Does

### Flask Application (app/app.py)
- Simple HTTP server on port 5000
- `/` endpoint returns "Hello World!" in JSON
- `/health` endpoint for health checks
- Used for liveness and readiness probes

### Kind Cluster
- Kubernetes-in-Docker for local development
- 3 nodes (1 control-plane, 2 workers)
- Port mappings for HTTP/HTTPS/NodePort

### ArgoCD
- GitOps tool for continuous deployment
- Automatic sync from Git repository
- Web UI for application management
- Located in `argocd` namespace

### Argo Rollouts
- Progressive deployment controller
- Implements canary rollout strategy
- 20% → 50% → 100% traffic shifting
- Automated analysis and rollback capability
- Located in `argo-rollouts` namespace

### Canary Deployment Strategy
1. Deploy new version to small % of traffic (20%)
2. Monitor for errors and issues (5 minute pause)
3. Gradually increase traffic (50%, 5 minute pause)
4. Roll out fully to 100% if all checks pass

## 🔄 Workflow

### Setup Workflow
```
1. Create Kind cluster (3 nodes)
   ↓
2. Build Docker image
   ↓
3. Load image into cluster
   ↓
4. Install ArgoCD
   ↓
5. Install Argo Rollouts
   ↓
6. Deploy application
   ↓
✅ Ready to use
```

### Deployment Workflow (choose one strategy)

**Strategy 1: Standard Deployment**
```
kubectl apply -f k8s/ → Immediate full rollout
```

**Strategy 2: Argo Rollouts (Canary)**
```
kubectl apply -f rollouts/ → Progressive rollout with safety checks
```

**Strategy 3: ArgoCD (GitOps)**
```
kubectl apply -f argocd/ → Automatic sync from Git repository
```

## 📊 Project Structure Visualization

```
HELLO-ARGOCD (Your Project)
│
├── 📱 Application Layer (app/)
│   ├── Python Flask app
│   ├── Docker container
│   └── Health checks
│
├── 🎯 Kubernetes Layer (k8s/ & rollouts/)
│   ├── Namespace
│   ├── Deployment/Rollout
│   ├── Services (ClusterIP, NodePort)
│   └── Probes (liveness, readiness)
│
├── 🤖 GitOps Layer (argocd/)
│   ├── ArgoCD Application definitions
│   └── Automatic sync from Git
│
├── 🔧 Automation (scripts/)
│   ├── Setup scripts
│   ├── Management scripts
│   └── Cleanup script
│
└── 📚 Documentation
    ├── README.md
    ├── SETUP_GUIDE.md
    ├── QUICK_REFERENCE.md
    ├── START_HERE.md (you are here)
    └── This file
```

## ✅ Verification Checklist

After setup, verify everything works:

```bash
# Cluster running
kubectl cluster-info

# Nodes ready
kubectl get nodes

# Namespaces created
kubectl get namespace

# ArgoCD running
kubectl get pods -n argocd

# Argo Rollouts running
kubectl get pods -n argo-rollouts

# Application running
kubectl get pods -n hello-world

# Services accessible
kubectl get svc -n hello-world

# Access application
curl http://localhost:30080
# or
kubectl port-forward svc/hello-world -n hello-world 5000:80
curl http://localhost:5000
```

## 🆘 Need Help?

1. **Quick question?** → Check `QUICK_REFERENCE.md`
2. **Setup stuck?** → See `SETUP_GUIDE.md` → Troubleshooting
3. **Want details?** → Read `SETUP_GUIDE.md`
4. **Just starting?** → Read `START_HERE.md`

## 📞 Common Issues

| Issue | Solution |
|-------|----------|
| Scripts not running | `chmod +x scripts/*.sh` |
| Port already in use | Change port in `kubectl port-forward` command |
| Image not found | `docker build -t hello-world:1.0 ./app` |
| Pods not starting | `kubectl describe pod <name> -n hello-world` |
| ArgoCD not accessible | `kubectl port-forward svc/argocd-server -n argocd 8080:443` |

## 📚 External Resources

- [Kind Documentation](https://kind.sigs.k8s.io/)
- [ArgoCD Documentation](https://argoproj.github.io/argo-cd/)
- [Argo Rollouts Documentation](https://argoproj.github.io/argo-rollouts/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Flask Documentation](https://flask.palletsprojects.com/)

## 🎓 Learning Path

1. **Beginner**: Start with standard Kubernetes deployment (`k8s/`)
2. **Intermediate**: Try Argo Rollouts canary deployment (`rollouts/`)
3. **Advanced**: Set up GitOps with ArgoCD (`argocd/`)
4. **Expert**: Combine all three and add monitoring/observability

## 🔗 File Relationships

```
Application Code (app/)
    ↓
Docker Image (app/Dockerfile)
    ↓
Kubernetes Manifests (k8s/, rollouts/)
    ↓
ArgoCD Application (argocd/)
    ↓
Git Repository (Deployed via ArgoCD)
    ↓
Kubernetes Cluster (Kind)
    ↓
Running Pods
    ↓
Services (ClusterIP, NodePort)
    ↓
External Access (port-forward, NodePort)
```

---

**Navigation Guide**:
- 🎯 **Just starting?** → [START_HERE.md](START_HERE.md)
- 📖 **Want details?** → [SETUP_GUIDE.md](SETUP_GUIDE.md)
- ⚡ **Quick commands?** → [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
- 🏠 **Project overview?** → [README.md](README.md)

**Version**: 1.0  
**Last Updated**: February 9, 2026

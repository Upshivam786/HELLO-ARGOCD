# Getting Started with Hello World + ArgoCD + Argo Rollouts

## ✨ What You Have

You now have a complete, production-ready setup with:

✅ **Hello World Flask Application** - Simple Python API
✅ **Dockerized Application** - Container-ready with health checks
✅ **Kind Cluster** - Local Kubernetes environment with 3 nodes
✅ **ArgoCD** - GitOps continuous deployment
✅ **Argo Rollouts** - Progressive canary deployments
✅ **Automated Setup Scripts** - One-command deployment
✅ **Complete Documentation** - Guides and troubleshooting

## 🚀 Start Here (Choose One)

### Option 1: Automated Setup (Recommended) ⭐
```bash
cd /home/user/HELLO-ARGOCD
chmod +x scripts/*.sh
bash scripts/setup-complete.sh
```
**Time**: ~10 minutes  
**Includes**: Everything in one command

### Option 2: Using Make
```bash
cd /home/user/HELLO-ARGOCD
make setup
```
**Time**: ~10 minutes  
**Includes**: Everything via Makefile

### Option 3: Manual Step-by-Step
```bash
cd /home/user/HELLO-ARGOCD
chmod +x scripts/*.sh

# Step 1: Create cluster
bash scripts/setup-kind.sh

# Step 2: Build and load app
bash scripts/build-and-load.sh

# Step 3: Install ArgoCD
bash scripts/setup-argocd.sh

# Step 4: Install Argo Rollouts
bash scripts/setup-rollouts.sh

# Step 5: Deploy application
kubectl apply -f k8s/
```
**Time**: ~15 minutes  
**Includes**: Full control at each step

## 📂 Project Files

```
HELLO-ARGOCD/
│
├── app/                          # Flask Hello World Application
│   ├── app.py                   # Main application (defines /health endpoint)
│   ├── Dockerfile               # Container definition
│   └── requirements.txt          # Python dependencies
│
├── k8s/                          # Kubernetes Manifests (Standard)
│   ├── namespace.yaml           # Creates hello-world namespace
│   ├── deployment.yaml          # 3-replica deployment
│   └── service.yaml             # ClusterIP + NodePort services
│
├── rollouts/                     # Argo Rollouts Manifests (Canary)
│   └── rollout.yaml             # Canary strategy: 20% → 50% → 100%
│
├── argocd/                       # ArgoCD Application Manifests
│   ├── application.yaml         # Standard deployment via GitOps
│   └── argocd-app.yaml          # Rollouts deployment via GitOps
│
├── scripts/                      # Automation Scripts
│   ├── setup-kind.sh            # Create Kind cluster
│   ├── setup-argocd.sh          # Install ArgoCD
│   ├── setup-rollouts.sh        # Install Argo Rollouts
│   ├── build-and-load.sh        # Build & load Docker image
│   ├── setup-complete.sh        # Run all above
│   ├── monitor.sh               # Show cluster status
│   └── cleanup.sh               # Delete cluster safely
│
├── Makefile                      # Convenience commands (make help)
├── README.md                     # Project overview
├── SETUP_GUIDE.md               # Detailed setup instructions
├── QUICK_REFERENCE.md           # Command reference
└── .env.example                 # Environment template
```

## 🌐 After Setup: Access Points

### 1. **Hello World Application**
```bash
# Via port-forward:
kubectl port-forward svc/hello-world -n hello-world 5000:80
curl http://localhost:5000

# Or via NodePort (no port-forward needed):
curl http://localhost:30080
```

### 2. **ArgoCD Dashboard**
```bash
# Start port-forward:
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Open in browser: https://localhost:8080
# Username: admin
# Password (from terminal):
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### 3. **Argo Rollouts Dashboard**
```bash
kubectl argo rollouts dashboard
# Opens at http://localhost:3100
```

## 📋 Deployment Strategies Explained

### Strategy 1: Standard Kubernetes Deployment
- **File**: `k8s/deployment.yaml`
- **Behavior**: Deploys all 3 replicas immediately
- **Use Case**: Development, non-critical apps
- **Command**: `kubectl apply -f k8s/deployment.yaml`

### Strategy 2: Canary Rollout (Argo Rollouts)
- **File**: `rollouts/rollout.yaml`
- **Behavior**: Gradual rollout with traffic shifting
  - 20% canary, 80% stable (5 min)
  - 50% canary, 50% stable (5 min)
  - 100% canary (full)
- **Use Case**: Production, risk reduction
- **Command**: `kubectl apply -f rollouts/rollout.yaml`

### Strategy 3: GitOps Deployment (ArgoCD)
- **Files**: `argocd/application.yaml` and `argocd/argocd-app.yaml`
- **Behavior**: Automatic sync from Git repo
- **Use Case**: Multi-team, declarative infrastructure
- **Command**: `kubectl apply -f argocd/application.yaml`

## 🔄 Common Tasks

### View All Resources
```bash
make monitor
# or
bash scripts/monitor.sh
```

### View Application Logs
```bash
make logs
# or
kubectl logs -n hello-world -l app=hello-world -f
```

### Update Application Version
```bash
# 1. Edit app/app.py
# 2. Rebuild image:
docker build -t hello-world:2.0 ./app

# 3. Load to cluster:
kind load docker-image hello-world:2.0 --name hello-argocd

# 4. Update deployment:
kubectl set image deployment/hello-world \
  hello-world=hello-world:2.0 -n hello-world --record
```

### Delete Everything
```bash
make clean
# or
bash scripts/cleanup.sh
```

## 📖 Documentation

| File | Contents |
|------|----------|
| `README.md` | Project overview and features |
| `SETUP_GUIDE.md` | Detailed step-by-step instructions |
| `QUICK_REFERENCE.md` | Command reference and troubleshooting |
| `Makefile` | Convenient make targets |

Read SETUP_GUIDE.md for comprehensive documentation including:
- Architecture diagrams
- Detailed troubleshooting
- Common issues and solutions
- Monitoring commands
- Additional resources

## 🎯 Next Steps

1. **Run Setup**:
   ```bash
   bash scripts/setup-complete.sh
   ```

2. **Verify Everything Works**:
   ```bash
   make monitor
   ```

3. **Access Applications**:
   ```bash
   make app-ui        # Application
   make argocd-ui     # ArgoCD dashboard
   ```

4. **Explore**:
   - Check ArgoCD UI to see application sync status
   - View Argo Rollouts dashboard
   - Check pod logs: `make logs`

5. **Read the Docs**:
   - For detailed setup: `SETUP_GUIDE.md`
   - For quick reference: `QUICK_REFERENCE.md`
   - For troubleshooting: See SETUP_GUIDE.md → Troubleshooting

## 🐛 Troubleshooting

### "Command not found"
```bash
# Make sure scripts are executable:
chmod +x scripts/*.sh

# Use full path:
bash scripts/setup-kind.sh
# or use Make:
make setup-kind
```

### "Cannot connect to cluster"
```bash
# Check if cluster is running:
kind get clusters

# Create cluster:
make setup-kind
```

### "Image pull errors"
```bash
# Rebuild and reload:
make load

# Or manually:
docker build -t hello-world:1.0 ./app
kind load docker-image hello-world:1.0 --name hello-argocd
```

### See More Issues
See `SETUP_GUIDE.md` → "Monitoring and Troubleshooting" section

## 💡 Key Concepts

- **Kind**: Kubernetes-in-Docker for local development
- **ArgoCD**: GitOps tool - applications follow Git state
- **Argo Rollouts**: Progressive deployment controller
- **Canary Deployment**: Gradual rollout to reduce risk

## 📞 Need Help?

Check these resources in order:
1. `QUICK_REFERENCE.md` - Quick commands and FAQ
2. `SETUP_GUIDE.md` → Troubleshooting section
3. Script output - Each script provides helpful messages
4. `make help` - Shows available commands

---

**Version**: 1.0  
**Created**: February 9, 2026  
**Ready to run**: ✅

## 🎉 You're All Set!

Everything is prepared. Run:
```bash
bash scripts/setup-complete.sh
```

Or use Make:
```bash
make setup
```

Enjoy your Hello World + ArgoCD + Argo Rollouts setup!

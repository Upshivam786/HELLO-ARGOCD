# Complete Setup Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Architecture Overview](#architecture-overview)
3. [Quick Start](#quick-start)
4. [Detailed Setup](#detailed-setup)
5. [Deployment Strategies](#deployment-strategies)
6. [Monitoring and Troubleshooting](#monitoring-and-troubleshooting)
7. [Clean Up](#clean-up)

## Prerequisites

Before starting, ensure you have the following installed:

### Required Tools
- **Docker** (v20.10+) - [Install](https://docs.docker.com/get-docker/)
- **Kind** (v0.20+) - [Install](https://kind.sigs.k8s.io/docs/user/quick-start/#installation)
- **kubectl** (v1.27+) - [Install](https://kubernetes.io/docs/tasks/tools/)
- **Helm** (v3.12+) - [Install](https://helm.sh/docs/intro/install/)
- **Git** - [Install](https://git-scm.com/downloads)

### Verify Installation
```bash
docker --version
kind version
kubectl version --client
helm version
git --version
```

## Architecture Overview

### Components

```
┌─────────────────────────────────────────────────────────┐
│                    Kind Cluster                         │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │           hello-world namespace                  │  │
│  ├──────────────────────────────────────────────────┤  │
│  │                                                  │  │
│  │  ┌─────────────┐    ┌─────────────┐             │  │
│  │  │  Rollout 1  │    │  Rollout 2  │ (canary)   │  │
│  │  │   (stable)  │    │   (5% traf) │             │  │
│  │  └─────────────┘    └─────────────┘             │  │
│  │                                                  │  │
│  │  ┌──────────────────────────────────────────┐   │  │
│  │  │  Services (Stable, Canary, NodePort)     │   │  │
│  │  └──────────────────────────────────────────┘   │  │
│  │                                                  │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │            argocd namespace                      │  │
│  ├──────────────────────────────────────────────────┤  │
│  │  ┌─────────────────────────────────────────┐    │  │
│  │  │  ArgoCD Server & Controller             │    │  │
│  │  │  - Git Sync                             │    │  │
│  │  │  - Application Management               │    │  │
│  │  │  - Diff Detection                       │    │  │
│  │  └─────────────────────────────────────────┘    │  │
│  │                                                  │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │          argo-rollouts namespace                │  │
│  ├──────────────────────────────────────────────────┤  │
│  │  ┌─────────────────────────────────────────┐    │  │
│  │  │  Argo Rollouts Controller                │    │  │
│  │  │  - Progressive Rollouts                  │    │  │
│  │  │  - Canary Deployments                    │    │  │
│  │  │  - Analysis Runs                         │    │  │
│  │  └─────────────────────────────────────────┘    │  │
│  │                                                  │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

## Quick Start

### Automated Setup (Recommended)
```bash
# Make all scripts executable
chmod +x scripts/*.sh

# Run complete setup
bash scripts/setup-complete.sh
```

### Step-by-Step Manual Setup
```bash
# 1. Create Kind cluster
bash scripts/setup-kind.sh

# 2. Build and load application
bash scripts/build-and-load.sh

# 3. Install ArgoCD
bash scripts/setup-argocd.sh

# 4. Install Argo Rollouts
bash scripts/setup-rollouts.sh

# 5. Deploy application
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

## Detailed Setup

### 1. Create Kind Cluster

```bash
bash scripts/setup-kind.sh
```

This script:
- Checks for Kind installation
- Deletes any existing cluster with the same name
- Creates a 3-node Kind cluster with port mappings
- Configures port forwarding for HTTP/HTTPS and NodePort

**Verify cluster creation:**
```bash
kubectl cluster-info
kubectl get nodes
```

### 2. Build Application Image

```bash
bash scripts/build-and-load.sh
```

This script:
- Builds the Flask Hello World application
- Tags it as `hello-world:1.0`
- Loads it into the Kind cluster

**Verify image:**
```bash
docker images | grep hello-world
kind load docker-image hello-world:1.0 --name hello-argocd
```

### 3. Install ArgoCD

```bash
bash scripts/setup-argocd.sh
```

This script:
- Creates the `argocd` namespace
- Adds Argo Helm repository
- Installs ArgoCD using Helm
- Outputs the initial admin password

**Access ArgoCD:**
```bash
# Port forward to ArgoCD server
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Open browser: https://localhost:8080
# Username: admin
# Password: <from above>
```

### 4. Install Argo Rollouts

```bash
bash scripts/setup-rollouts.sh
```

This script:
- Creates the `argo-rollouts` namespace
- Adds Argo Helm repository
- Installs Argo Rollouts
- Waits for controller to be ready

**Verify installation:**
```bash
kubectl rollout status deployment/argo-rollouts -n argo-rollouts
kubectl get crds | grep rollout
```

### 5. Deploy Application with Standard Deployment

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

**Verify deployment:**
```bash
kubectl get pods -n hello-world
kubectl get svc -n hello-world
```

### 6. Access the Application

```bash
# Via port-forward
kubectl port-forward svc/hello-world -n hello-world 5000:80

# Via NodePort
curl http://localhost:30080

# Or check the pod directly
kubectl logs -n hello-world -f <pod-name>
```

## Deployment Strategies

### Strategy 1: Standard Deployment (Immediate)

**File**: `k8s/deployment.yaml`

Deploys all replicas immediately. Best for non-critical applications or testing.

```bash
kubectl apply -f k8s/deployment.yaml
```

### Strategy 2: Canary Rollout with Argo Rollouts

**File**: `rollouts/rollout.yaml`

Gradually rolls out new versions with traffic shifting:
1. **Step 1**: 20% traffic to canary, pause for 5 minutes
2. **Step 2**: 50% traffic to canary, pause for 5 minutes
3. **Step 3**: 100% traffic to canary (full rollout)

```bash
# Deploy with Argo Rollouts
kubectl apply -f k8s/namespace.yaml
kubectl apply -f rollouts/rollout.yaml

# Monitor rollout
kubectl argo rollouts get rollout hello-world -n hello-world

# Watch rollout progress
kubectl argo rollouts get rollout hello-world -n hello-world --watch

# View dashboard
kubectl argo rollouts dashboard
```

### Strategy 3: GitOps with ArgoCD

**File**: `argocd/application.yaml`

ArgoCD continuously syncs applications from Git repository:

```bash
# Update repository URL in argocd/application.yaml
# Then apply:
kubectl apply -f argocd/application.yaml

# Check sync status
kubectl get application -n argocd

# Manually trigger sync
argocd app sync hello-world
```

## Monitoring and Troubleshooting

### Monitor Application Status

```bash
# All-in-one monitoring
bash scripts/monitor.sh

# Detailed pod information
kubectl describe pod -n hello-world <pod-name>

# Logs from specific pod
kubectl logs -n hello-world <pod-name> -f

# Resource usage
kubectl top pods -n hello-world
```

### Monitor Rollouts

```bash
# Get rollout status
kubectl argo rollouts get rollout hello-world -n hello-world

# Describe rollout details
kubectl describe rollout hello-world -n hello-world

# Monitor in real-time
kubectl argo rollouts watch hello-world -n hello-world

# View rollout history
kubectl argo rollouts history hello-world -n hello-world
```

### Monitor ArgoCD

```bash
# Check ArgoCD components
kubectl get pods -n argocd

# View application status
kubectl get application -n argocd

# Check sync status
argocd app list

# View application details
argocd app get hello-world
```

### Common Issues

#### Issue: Pods not starting
```bash
# Check pod events
kubectl describe pod -n hello-world <pod-name>

# Check logs
kubectl logs -n hello-world <pod-name>

# Check image availability
docker images | grep hello-world
```

#### Issue: Image pull errors
```bash
# Reload image into Kind
kind load docker-image hello-world:1.0 --name hello-argocd

# Update image pull policy
kubectl set image deployment/hello-world hello-world=hello-world:1.0 \
  -n hello-world --record
```

#### Issue: ArgoCD not syncing
```bash
# Check ArgoCD server logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-server

# Manually trigger sync
argocd app sync hello-world --force

# Check repository credentials
kubectl get secret -n argocd repo-credentials
```

#### Issue: Rollout stuck
```bash
# Check rollout status
kubectl describe rollout hello-world -n hello-world

# Check analysis run status
kubectl get analysisrun -n hello-world

# Abort rollout if needed
kubectl argo rollouts abort rollout hello-world -n hello-world
```

## Clean Up

```bash
# Full cleanup with confirmation
bash scripts/cleanup.sh

# Or manually delete cluster
kind delete cluster --name hello-argocd

# Remove Docker image
docker rmi hello-world:1.0
```

## Additional Resources

### Documentation
- [Kind Documentation](https://kind.sigs.k8s.io/)
- [ArgoCD Documentation](https://argoproj.github.io/argo-cd/)
- [Argo Rollouts Documentation](https://argoproj.github.io/argo-rollouts/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

### Useful Commands

```bash
# Get cluster info
kubectl cluster-info
kubectl get nodes -o wide

# Get all resources
kubectl get all -n hello-world

# Get resource details
kubectl get <resource> -n <namespace> -o yaml

# Port forwarding
kubectl port-forward svc/<service-name> -n <namespace> <local-port>:<service-port>

# View logs
kubectl logs <pod-name> -n <namespace> -f

# Execute commands in pod
kubectl exec -it <pod-name> -n <namespace> -- /bin/bash

# Update image
kubectl set image deployment/<deployment-name> <container>=<image> -n <namespace>
```

---

**Last Updated**: February 9, 2026

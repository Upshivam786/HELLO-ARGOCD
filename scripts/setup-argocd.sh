#!/bin/bash

set -e

echo "=========================================="
echo "Installing ArgoCD"
echo "=========================================="

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install it first."
    exit 1
fi

# Check if helm is installed
if ! command -v helm &> /dev/null; then
    echo "❌ helm is not installed. Please install it first."
    echo "   Visit: https://helm.sh/docs/intro/install/"
    exit 1
fi

# Check cluster connectivity
echo "🔍 Checking cluster connectivity..."
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to cluster. Make sure Kind cluster is running."
    exit 1
fi

echo "📦 Creating argocd namespace..."
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

echo "📦 Adding ArgoCD Helm repository..."
helm repo add argo https://argoproj.github.io/argo-helm || true
helm repo update

echo "🚀 Installing ArgoCD..."
helm install argocd argo/argo-cd \
    --namespace argocd \
    --set server.service.type=LoadBalancer \
    --set server.insecure=true \
    --wait \
    --timeout 5m

echo "⏳ Waiting for ArgoCD server to be ready..."
kubectl rollout status deployment/argocd-server -n argocd --timeout=5m

echo "✅ ArgoCD installed successfully!"
echo ""
echo "📝 Getting initial admin password..."
INITIAL_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
echo "   Username: admin"
echo "   Password: $INITIAL_PASSWORD"
echo ""
echo "🌐 Access ArgoCD UI:"
echo "   kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo "   Open: https://localhost:8080"

#!/bin/bash

set -e

echo "=========================================="
echo "Installing Argo Rollouts"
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

echo "📦 Creating argo-rollouts namespace..."
kubectl create namespace argo-rollouts --dry-run=client -o yaml | kubectl apply -f -

echo "📦 Adding Argo Helm repository..."
helm repo add argo https://argoproj.github.io/argo-helm || true
helm repo update

echo "🚀 Installing Argo Rollouts..."
helm install argo-rollouts argo/argo-rollouts \
    --namespace argo-rollouts \
    --wait \
    --timeout 5m

echo "⏳ Waiting for Argo Rollouts to be ready..."
kubectl rollout status deployment/argo-rollouts -n argo-rollouts --timeout=5m

echo "✅ Argo Rollouts installed successfully!"
echo ""
echo "📝 Next steps:"
echo "   1. Build and load the Hello World image:"
echo "      docker build -t hello-world:1.0 ./app"
echo "      kind load docker-image hello-world:1.0 --name hello-argocd"
echo ""
echo "   2. Apply the rollout manifest:"
echo "      kubectl apply -f k8s/namespace.yaml"
echo "      kubectl apply -f rollouts/rollout.yaml"
echo ""
echo "   3. Monitor rollouts:"
echo "      kubectl argo rollouts get rollout hello-world -n hello-world"
echo "      kubectl argo rollouts dashboard"

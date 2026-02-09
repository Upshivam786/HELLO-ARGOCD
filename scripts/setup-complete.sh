#!/bin/bash

set -e

echo "=========================================="
echo "Complete Setup Script"
echo "=========================================="
echo ""

# Change to script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/.."

echo "📋 Step 1: Setting up Kind cluster..."
bash scripts/setup-kind.sh
echo ""

echo "📋 Step 2: Building and loading application image..."
bash scripts/build-and-load.sh
echo ""

echo "📋 Step 3: Installing ArgoCD..."
bash scripts/setup-argocd.sh
echo ""

echo "📋 Step 4: Installing Argo Rollouts..."
bash scripts/setup-rollouts.sh
echo ""

echo "📋 Step 5: Applying Kubernetes manifests..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
echo ""

echo "✅ Complete setup finished!"
echo ""
echo "=========================================="
echo "Next Steps"
echo "=========================================="
echo ""
echo "1. Access ArgoCD Dashboard:"
echo "   kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo "   Open: https://localhost:8080"
echo ""
echo "2. Get ArgoCD admin password:"
echo "   kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
echo ""
echo "3. Access Hello World application:"
echo "   kubectl port-forward svc/hello-world -n hello-world 5000:80"
echo "   Open: http://localhost:5000"
echo ""
echo "4. Deploy with Argo Rollouts (canary):"
echo "   kubectl apply -f rollouts/rollout.yaml"
echo ""
echo "5. Monitor rollout:"
echo "   kubectl argo rollouts get rollout hello-world -n hello-world"
echo "   kubectl argo rollouts dashboard"
echo ""

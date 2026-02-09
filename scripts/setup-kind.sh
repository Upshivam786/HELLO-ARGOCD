#!/bin/bash

set -e

echo "=========================================="
echo "Setting up Kind Cluster"
echo "=========================================="

# Check if kind is installed
if ! command -v kind &> /dev/null; then
    echo "❌ kind is not installed. Please install it first."
    echo "   Visit: https://kind.sigs.k8s.io/docs/user/quick-start/#installation"
    exit 1
fi

# Check if docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

CLUSTER_NAME="hello-argocd"

# Delete existing cluster if it exists
if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
    echo "🗑️  Deleting existing cluster: $CLUSTER_NAME"
    kind delete cluster --name "$CLUSTER_NAME"
fi

echo "📦 Creating Kind cluster: $CLUSTER_NAME"
kind create cluster \
    --name "$CLUSTER_NAME" \
    --image kindest/node:v1.27.0 \
    --config - <<EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: $CLUSTER_NAME
nodes:
- role: control-plane
  extraPortMappings:
  - containerPort: 80
    hostPort: 80
    listenAddress: "127.0.0.1"
  - containerPort: 443
    hostPort: 443
    listenAddress: "127.0.0.1"
  - containerPort: 30080
    hostPort: 30080
    listenAddress: "127.0.0.1"
- role: worker
- role: worker
EOF

echo "✅ Kind cluster created successfully!"
echo ""
echo "Next steps:"
echo "  1. bash scripts/setup-argocd.sh"
echo "  2. bash scripts/setup-rollouts.sh"
echo "  3. kubectl apply -f argocd/application.yaml"

#!/bin/bash

set -e

echo "=========================================="
echo "Building and Loading Application"
echo "=========================================="

CLUSTER_NAME="hello-argocd"
IMAGE_NAME="hello-world"
IMAGE_TAG="1.0"

# Check if docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

echo "🐳 Building Docker image: $IMAGE_NAME:$IMAGE_TAG"
docker build -t "$IMAGE_NAME:$IMAGE_TAG" ./app

echo "📦 Loading image into Kind cluster: $CLUSTER_NAME"
kind load docker-image "$IMAGE_NAME:$IMAGE_TAG" --name "$CLUSTER_NAME"

echo "✅ Image built and loaded successfully!"
echo ""
echo "Next steps:"
echo "  1. kubectl apply -f k8s/namespace.yaml"
echo "  2. kubectl apply -f k8s/deployment.yaml"
echo "  3. kubectl apply -f k8s/service.yaml"
echo ""
echo "Or use ArgoCD:"
echo "  kubectl apply -f argocd/application.yaml"
echo ""
echo "For Argo Rollouts:"
echo "  kubectl apply -f rollouts/rollout.yaml"

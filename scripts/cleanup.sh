#!/bin/bash

set -e

echo "=========================================="
echo "Cleanup: Removing Kind Cluster"
echo "=========================================="
echo ""

CLUSTER_NAME="hello-argocd"

read -p "Are you sure you want to delete the Kind cluster '$CLUSTER_NAME'? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🗑️  Deleting cluster: $CLUSTER_NAME"
    kind delete cluster --name "$CLUSTER_NAME"
    echo "✅ Cluster deleted successfully!"
else
    echo "❌ Cleanup cancelled."
fi

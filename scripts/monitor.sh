#!/bin/bash

set -e

echo "=========================================="
echo "Monitoring Application"
echo "=========================================="
echo ""

echo "📊 Cluster Nodes:"
kubectl get nodes -o wide
echo ""

echo "📦 Pods in hello-world namespace:"
kubectl get pods -n hello-world -o wide
echo ""

echo "🌐 Services in hello-world namespace:"
kubectl get svc -n hello-world
echo ""

echo "📈 Deployment Status:"
kubectl get deployment -n hello-world -o wide
echo ""

echo "💾 Persistent Resources:"
kubectl get all -n hello-world
echo ""

echo "🏥 Health Checks:"
echo "Liveness probes:"
kubectl get pods -n hello-world -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}'

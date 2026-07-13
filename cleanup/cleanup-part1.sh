#!/bin/bash

# Cleanup script for Part 1 resources

echo "=== Part 1 Cleanup Starting ==="

# Delete all pods from Part 1
echo "Deleting pods..."

kubectl delete pod no-volume-example --ignore-not-found=true
kubectl delete pod emptydir-sharing --ignore-not-found=true
kubectl delete pod emptydir-cache --ignore-not-found=true
kubectl delete pod hostpath-basic --ignore-not-found=true
kubectl delete pod hostpath-basic-new --ignore-not-found=true
kubectl delete pod hostpath-system-info --ignore-not-found=true

# Wait for pods to terminate
echo "Waiting for pods to terminate..."
sleep 10

# Clean up host files (if using Minikube)
if command -v minikube >/dev/null 2>&1; then
    echo "Cleaning up Minikube host files..."
    minikube ssh -- sudo rm -rf /tmp/k8s-hostpath-demo
    echo "Minikube host cleanup complete"
else
    echo "Manual cleanup required: Remove /tmp/k8s-hostpath-demo from your host."
fi

# Verify cleanup
echo "=== Verification ==="

REMAINING_PODS=$(kubectl get pods --no-headers 2>/dev/null | grep -E "(emptydir|hostpath|no-volume)" | wc -l)

echo "Remaining tutorial pods: $REMAINING_PODS"

if [ "$REMAINING_PODS" -eq 0 ]; then
    echo "✅ Part 1 cleanup complete!"
else
    echo "⚠️ Some pods may still be terminating."
    echo "Run: kubectl get pods"
fi

echo "=== Part 1 Cleanup Finished ==="
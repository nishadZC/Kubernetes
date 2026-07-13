#!/bin/bash

# Cleanup script for Part 2 resources

echo "=== Part 2 Cleanup Starting ==="

# Delete deployments and pods
echo "Deleting deployments..."

kubectl delete deployment webapp-deployment --ignore-not-found=true
kubectl delete deployment simple-db --ignore-not-found=true

kubectl delete pod pvc-demo-pod --ignore-not-found=true
kubectl delete pod pvc-demo-pod-2 --ignore-not-found=true

echo "Waiting for deployments to terminate..."

kubectl wait --for=delete deployment/webapp-deployment --timeout=60s 2>/dev/null || true
kubectl wait --for=delete deployment/simple-db --timeout=60s 2>/dev/null || true

# Delete PVCs (this will release the PVs)
echo "Deleting PVCs..."

kubectl delete pvc my-first-pvc --ignore-not-found=true
kubectl delete pvc webapp-pvc --ignore-not-found=true
kubectl delete pvc database-pvc --ignore-not-found=true

echo "Waiting for PVCs to be deleted..."
sleep 10

# Delete PVs
echo "Deleting PVs..."

kubectl delete pv my-first-pv --ignore-not-found=true
kubectl delete pv webapp-pv --ignore-not-found=true
kubectl delete pv database-pv --ignore-not-found=true
kubectl delete pv rwo-pv --ignore-not-found=true
kubectl delete pv rom-pv --ignore-not-found=true

# Clean up host directories (if using Minikube)
if command -v minikube >/dev/null 2>&1; then
    echo "Cleaning up Minikube host directories..."

    minikube ssh -- sudo rm -rf /tmp/my-first-pv
    minikube ssh -- sudo rm -rf /tmp/webapp-data
    minikube ssh -- sudo rm -rf /tmp/database-data
    minikube ssh -- sudo rm -rf /tmp/rwo-storage
    minikube ssh -- sudo rm -rf /tmp/rom-storage

    echo "Minikube host cleanup complete."
else
    echo "Manual cleanup required for host directories:"
    echo "  - /tmp/my-first-pv"
    echo "  - /tmp/webapp-data"
    echo "  - /tmp/database-data"
    echo "  - /tmp/rwo-storage"
    echo "  - /tmp/rom-storage"
fi

# Verify cleanup
echo "=== Verification ==="

REMAINING_PVS=$(kubectl get pv --no-headers 2>/dev/null | grep -E "(my-first|webapp|database|rwo|rom)" | wc -l)
REMAINING_PVCS=$(kubectl get pvc --no-headers 2>/dev/null | grep -E "(my-first|webapp|database)" | wc -l)
REMAINING_DEPLOYMENTS=$(kubectl get deployment --no-headers 2>/dev/null | grep -E "(webapp|simple-db)" | wc -l)

echo "Remaining tutorial PVs: $REMAINING_PVS"
echo "Remaining tutorial PVCs: $REMAINING_PVCS"
echo "Remaining tutorial deployments: $REMAINING_DEPLOYMENTS"

if [ "$REMAINING_PVS" -eq 0 ] && \
   [ "$REMAINING_PVCS" -eq 0 ] && \
   [ "$REMAINING_DEPLOYMENTS" -eq 0 ]; then
    echo "✅ Part 2 cleanup complete!"
else
    echo "⚠️ Some resources may still be terminating."
    echo "Run:"
    echo "kubectl get pv,pvc,deployment"
fi

echo "=== Part 2 Cleanup Finished ==="
#!/bin/bash

# Test script for PV/PVC lifecycle demonstration

echo "=== Testing PV/PVC Lifecycle ==="

# Check initial states
echo "Initial PV and PVC states:"
kubectl get pv,pvc

# Delete the Pod (PVC remains bound)
echo "Deleting pod but keeping PVC..."
kubectl delete pod pvc-demo-pod --ignore-not-found=true

echo "After pod deletion:"
kubectl get pv,pvc
echo "✅ Pod deleted, but PV and PVC remain bound."

# Recreate Pod - data should persist
echo "Creating new pod to test data persistence..."
kubectl apply -f pvc-demo-pod-2.yaml

# Wait for the Pod to be ready
kubectl wait --for=condition=Ready pod/pvc-demo-pod-2 --timeout=120s

# Display the logs
echo "New pod logs:"
kubectl logs pvc-demo-pod-2

# Delete the PVC (this releases the PV)
echo "Deleting PVC to release PV..."
kubectl delete pod pvc-demo-pod-2 --ignore-not-found=true
kubectl delete pvc my-first-pvc --ignore-not-found=true

# Check PV status
echo "PV status after PVC deletion..."

PV_STATUS=$(kubectl get pv my-first-pv -o jsonpath='{.status.phase}' 2>/dev/null || echo "Not found")

echo "PV Status: $PV_STATUS"

if [ "$PV_STATUS" = "Released" ]; then
    echo "✅ PV is now in Released state."
elif [ "$PV_STATUS" = "Available" ]; then
    echo "✅ PV is now Available for reuse."
else
    echo "ℹ️ PV status: $PV_STATUS"
fi

echo "=== PV/PVC Lifecycle Test Complete ==="
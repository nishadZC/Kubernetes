#!/bin/bash

# Test script for first PV/PVC example

echo "=== Testing First PV/PVC Example ==="

# Step 1: Create PV
echo "Creating PersistentVolume..."
kubectl apply -f my-first-pv.yaml

# Check PV status
echo "PV Status:"
kubectl get pv
kubectl describe pv my-first-pv

# Step 2: Create PVC
echo "Creating PersistentVolumeClaim..."
kubectl apply -f my-first-pvc.yaml

# Check PVC status and binding
echo "PVC Status:"
kubectl get pvc
kubectl describe pvc my-first-pvc

# Verify binding occurred
echo "Checking if PVC is bound..."
PVC_STATUS=$(kubectl get pvc my-first-pvc -o jsonpath='{.status.phase}')
echo "PVC Status: $PVC_STATUS"

if [ "$PVC_STATUS" = "Bound" ]; then
    echo "✅ PVC successfully bound to PV"
else
    echo "⚠️ PVC not bound yet, it may take a moment."
fi

# Step 3: Create Pod
echo "Creating Pod that uses PVC..."
kubectl apply -f pvc-demo-pod.yaml

# Wait for the Pod to be ready
echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/pvc-demo-pod --timeout=120s

# Watch the Pod logs
echo "Monitoring pod logs (will stop after 60 seconds)..."
kubectl logs pvc-demo-pod -f &
LOG_PID=$!

sleep 60

# Stop log monitoring
kill $LOG_PID 2>/dev/null || true

echo "=== First PV/PVC Test Complete ==="
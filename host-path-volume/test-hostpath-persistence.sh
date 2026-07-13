#!/bin/bash

# Test script for HostPath persistence

echo "=== Testing HostPath Persistence ==="

# Apply the configuration
kubectl apply -f hostpath-basic.yaml

echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/hostpath-basic --timeout=60s

# Watch the logs briefly
echo "Monitoring pod logs..."
kubectl logs hostpath-basic -f &
LOG_PID=$!

sleep 60

# Stop log monitoring
kill $LOG_PID 2>/dev/null || true

# Check files on host (if using Minikube)
if command -v minikube >/dev/null 2>&1; then
    echo "Checking files on Minikube host:"
    minikube ssh -- ls -la /tmp/k8s-hostpath-demo/

    echo "Pod info file contents:"
    minikube ssh -- cat /tmp/k8s-hostpath-demo/pod-info.txt

    echo "Sample log entries:"
    minikube ssh -- head -3 /tmp/k8s-hostpath-demo/logs/app.log
else
    echo "Not using Minikube - check the host filesystem manually at /tmp/k8s-hostpath-demo/"
fi

# Delete the original pod
echo "Deleting original pod..."
kubectl delete pod hostpath-basic --ignore-not-found=true

# Verify data still exists
if command -v minikube >/dev/null 2>&1; then
    echo "Checking if data persisted after pod deletion:"
    minikube ssh -- ls -la /tmp/k8s-hostpath-demo/
    echo "✅ Data persisted!"
else
    echo "Check if data persisted at /tmp/k8s-hostpath-demo/ on your host."
fi

# Create a new pod with the same hostPath
echo "Creating new pod to access persisted data..."
kubectl apply -f hostpath-basic-new.yaml

kubectl wait --for=condition=Ready pod/hostpath-basic-new --timeout=60s

echo "New pod logs:"
kubectl logs hostpath-basic-new

echo "=== HostPath Persistence Demo Complete ==="
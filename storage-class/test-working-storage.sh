#!/bin/bash

echo "=== Testing Working Storage Demo ==="

# Function to wait for a resource condition
wait_for_condition() {
    local resource=$1
    local condition=$2
    local timeout=${3:-60}

    echo "Waiting for $resource to be $condition (timeout: ${timeout}s)..."
    kubectl wait --for=condition="$condition" "$resource" --timeout="${timeout}s"
}

# Function to display current resource status
check_status() {
    echo ""
    echo "=== Current Status ==="
    kubectl get storageclass,pv,pvc,pod -o wide
    echo ""
}

# Step 1: Deploy everything
echo "1. Deploying storage demo..."
kubectl apply -f working-storage-demo.yaml

# Step 2: Check initial status
echo "2. Initial status (PVC should be Pending)..."
sleep 3
check_status

# Step 3: Wait for the Pod to become ready
echo "3. Waiting for pod to be ready..."

if wait_for_condition "pod/storage-demo" "Ready" 60; then
    echo "✅ Pod is ready!"
else
    echo "❌ Pod failed to start. Debug information:"
    kubectl describe pod storage-demo
    exit 1
fi

# Step 4: Final status
echo "4. Final status (everything should be running)..."
check_status

# Step 5: Show the application logs
echo "5. Checking application logs..."
kubectl logs storage-demo --tail=20

# Step 6: Test persistence
echo ""
echo "6. Testing data persistence..."

echo "Current data in storage:"
kubectl exec storage-demo -- ls -la /data/
kubectl exec storage-demo -- cat /data/welcome.txt

echo ""
echo "✅ Storage demo is working!"
echo ""
echo "Useful commands:"
echo "  View live logs:"
echo "    kubectl logs -f storage-demo"
echo ""
echo "  Check stored files:"
echo "    kubectl exec storage-demo -- ls -la /data/"
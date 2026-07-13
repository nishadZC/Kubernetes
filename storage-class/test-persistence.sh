#!/bin/bash

echo "=== Testing Data Persistence ==="

# Step 1: Check current data
echo "1. Current data before deleting the Pod:"
kubectl exec storage-demo -- ls -la /data/
kubectl exec storage-demo -- wc -l /data/updates.log

# Step 2: Delete the Pod
echo ""
echo "2. Deleting Pod to test persistence..."
kubectl delete pod storage-demo

# Wait for the Pod to be deleted
kubectl wait --for=delete pod/storage-demo --timeout=30s

# Step 3: Recreate the Pod
echo ""
echo "3. Recreating Pod..."
kubectl apply -f working-storage-demo.yaml

# Wait for the new Pod to become ready
kubectl wait --for=condition=Ready pod/storage-demo --timeout=60s

# Give the container a few seconds to initialize
sleep 3

# Step 4: Verify that data persisted
echo ""
echo "4. Checking if data persisted after Pod recreation..."

kubectl exec storage-demo -- ls -la /data/
kubectl exec storage-demo -- cat /data/welcome.txt

echo ""
echo "Number of updates after Pod recreation:"
kubectl exec storage-demo -- wc -l /data/updates.log

echo ""
echo "✅ If you can still see the original files and update history, the PersistentVolume is working correctly!"
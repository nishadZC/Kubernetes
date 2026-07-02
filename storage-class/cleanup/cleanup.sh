#!/bin/bash

echo "=== Cleaning Up Storage Demo ==="

# Step 1: Delete the Pod
echo "1. Deleting Pod..."
kubectl delete pod storage-demo --ignore-not-found=true

# Step 2: Delete the PVC
echo "2. Deleting PersistentVolumeClaim..."
kubectl delete pvc demo-pvc --ignore-not-found=true

# Wait a few seconds for cleanup
sleep 5

# Step 3: Delete any remaining PersistentVolumes
echo "3. Deleting remaining PersistentVolumes..."
kubectl delete pv demo-pv-1 demo-pv-2 --ignore-not-found=true

# Step 4: Delete the StorageClass
echo "4. Deleting StorageClass..."
kubectl delete storageclass manual-storage --ignore-not-found=true

# Step 5: Verify cleanup
echo "5. Final status:"

if kubectl get storageclass,pv,pvc,pod 2>/dev/null | grep -E "(demo|manual-storage)"; then
    echo "⚠️ Some resources are still present."
else
    echo "✅ All demo resources have been cleaned up!"
fi

echo ""
echo "=== Cleanup Complete ==="
#!/bin/bash

# Test script for different access modes

echo "=== Testing Different Access Modes ==="

# Apply the PersistentVolume definitions
kubectl apply -f access-modes-example.yaml

# Display the created PersistentVolumes
echo "Created PVs with different access modes:"
kubectl get pv rwo-pv rom-pv -o wide

# Display details of the ReadWriteOnce PV
echo "RWO PV details:"
kubectl describe pv rwo-pv | grep -E "(Access Modes|Reclaim Policy)"

# Display details of the ReadOnlyMany PV
echo "ROM PV details:"
kubectl describe pv rom-pv | grep -E "(Access Modes|Reclaim Policy)"

echo "=== Access Modes Test Complete ==="
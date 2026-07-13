#!/bin/bash
# Test script for HostPath system info access
echo "=== Testing HostPath System Info Access ==="
# Apply and check system info
kubectl apply -f hostpath-system-info.yaml
echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/hostpath-system-info --
timeout=60s
echo "System information from host:"
kubectl logs hostpath-system-info
echo "=== HostPath System Info Demo Complete ==="
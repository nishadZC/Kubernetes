#!/bin/bash

# Test script for EmptyDir cache example

echo "=== Testing EmptyDir Cache Volume ==="

# Apply and test
kubectl apply -f emptydir-cache.yaml

echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/emptydir-cache --timeout=60s

# Start port forwarding
echo "Starting port forward..."
kubectl port-forward pod/emptydir-cache 8082:80 &
PORT_FORWARD_PID=$!

# Wait for port forward to establish
sleep 5

# Test the web application
echo "Testing web application:"
curl -s http://localhost:8080 || echo "Could not connect - check port forwarding"

# Check the mounted volumes
echo "Checking mounted volumes:"
kubectl exec emptydir-cache -- df -h | grep -E "(Filesystem|cache|tmp)"

echo "Checking cache directory contents:"
kubectl exec emptydir-cache -- ls -la /var/cache/nginx

echo "Checking temp directory contents:"
kubectl exec emptydir-cache -- ls -la /tmp/nginx

# Stop port forwarding
kill $PORT_FORWARD_PID 2>/dev/null || true

echo "=== EmptyDir Cache Demo Complete ==="
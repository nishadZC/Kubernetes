#!/bin/bash

# Test script for EmptyDir volume sharing

echo "=== Testing EmptyDir Volume Sharing ==="

# Apply the configuration
kubectl apply -f emptydir-sharing.yaml

echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/emptydir-sharing --timeout=60s

# Watch both containers working together
echo "Starting log monitoring..."

echo "Writer container logs:"
kubectl logs emptydir-sharing -c writer -f &
WRITER_PID=$!

echo "Waiting 10 seconds before showing reader logs..."
sleep 10

echo "Reader container logs:"
kubectl logs emptydir-sharing -c reader -f &
READER_PID=$!

# Let them run for demonstration
sleep 60

# Stop watching logs
echo "Stopping log monitoring..."
kill $WRITER_PID $READER_PID 2>/dev/null || true

# Check final state
echo "Final reader output:"
kubectl logs emptydir-sharing -c reader --tail=10

echo "=== EmptyDir Sharing Demo Complete ==="
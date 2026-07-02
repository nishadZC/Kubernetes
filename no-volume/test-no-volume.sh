#!/bin/bash

# Test script for demonstrating data loss without volumes

echo "=== Testing Data Loss Without Volumes ==="

# Apply and test
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: no-volume-example
spec:
  containers:
    - name: data-loss-demo
      image: busybox
      command: ["sh", "-c"]
      args:
        - |
          echo "Creating important data..."
          echo "Important data: $(date)" > /tmp/important.txt
          echo "Data created! Check it:"
          cat /tmp/important.txt
          echo "Sleeping for 60 seconds..."
          sleep 60
EOF

echo "Waiting for pod to be ready..."
kubectl wait --for=condition=Ready pod/no-volume-example --timeout=60s

echo "Checking pod logs..."
kubectl logs no-volume-example

echo "Deleting pod..."
kubectl delete pod no-volume-example

echo "Recreating pod to demonstrate data loss..."

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: no-volume-example
spec:
  containers:
    - name: data-loss-demo
      image: busybox
      command: ["sh", "-c"]
      args:
        - |
          echo "Looking for previous data..."
          if [ -f /tmp/important.txt ]; then
            echo "Data found:"
            cat /tmp/important.txt
          else
            echo "ERROR: Data not found - demonstrating data loss!"
          fi
          sleep 30
EOF

kubectl wait --for=condition=Ready pod/no-volume-example --timeout=60s

kubectl logs no-volume-example

# Cleanup
kubectl delete pod no-volume-example --ignore-not-found=true

echo "=== Data Loss Demo Complete ==="
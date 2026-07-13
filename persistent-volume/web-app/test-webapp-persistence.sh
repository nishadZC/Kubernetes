#!/bin/bash

# Test script for web application persistence

echo "=== Testing Web Application with Persistent Storage ==="

# Deploy the web application with persistent storage
kubectl apply -f webapp-storage.yaml

# Check deployment status
echo "Checking deployment status..."
kubectl get deployment,pod,pvc,pv

# Wait for the deployment to be ready
echo "Waiting for deployment to be ready..."
kubectl wait --for=condition=Available deployment/webapp-deployment --timeout=120s

# Start port forwarding
echo "Starting port forward to access the application..."
kubectl port-forward deployment/webapp-deployment 8085:80 &
PORT_FORWARD_PID=$!

# Wait for port forwarding to be established
sleep 5

# Test the application
echo "Testing web application:"
curl -s http://localhost:8085 || echo "Could not connect to application"

# Test persistence by scaling the deployment
echo "Testing persistence by scaling deployment..."

kubectl scale deployment webapp-deployment --replicas=0

kubectl wait --for=delete pod -l app=webapp --timeout=60s

echo "Scaled down to 0 replicas"

kubectl scale deployment webapp-deployment --replicas=1

kubectl wait --for=condition=Available deployment/webapp-deployment --timeout=120s

echo "Scaled back up to 1 replica"

# Wait for the new Pod to start
sleep 5

# Test the application again
echo "Testing after scaling:"
curl -s http://localhost:8085 || echo "Could not connect after scaling"

# Stop port forwarding
kill $PORT_FORWARD_PID 2>/dev/null || true

echo "=== Web Application Persistence Test Complete ==="
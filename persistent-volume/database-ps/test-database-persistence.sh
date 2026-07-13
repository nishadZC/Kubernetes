#!/bin/bash

# Test script for database persistence

echo "=== Testing Database with Persistent Storage ==="

# Deploy the database with persistent storage
kubectl apply -f database-storage.yaml

echo "Waiting for database deployment to be ready..."
kubectl wait --for=condition=Available deployment/simple-db --timeout=120s

# Watch database logs for a while
echo "Monitoring database logs..."
kubectl logs -f deployment/simple-db &
LOG_PID=$!

sleep 30

# Stop log monitoring
kill $LOG_PID 2>/dev/null || true

# Simulate a database restart
echo "Simulating database restart..."
kubectl delete pod -l app=simple-db --ignore-not-found=true

# Wait for the new Pod to become available
echo "Waiting for database to restart..."
kubectl wait --for=condition=Available deployment/simple-db --timeout=120s

# Verify that data persisted
echo "Checking if data persisted after restart..."
kubectl logs deployment/simple-db --tail=20

# Add a new user to test write persistence
echo "Testing write operations..."
kubectl exec deployment/simple-db -- sh -c \
'echo "user3,Charlie,charlie@example.com" >> /db-data/tables/users.csv'

# Display the updated user list
echo "Updated user list:"
kubectl exec deployment/simple-db -- cat /db-data/tables/users.csv

echo "=== Database Persistence Test Complete ==="
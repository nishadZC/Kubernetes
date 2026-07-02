Kubernetes Deployment and Troubleshooting Documentation
1. Introduction
This documentation explains how to deploy a MySQL database and an application on Kubernetes using ConfigMaps, Secrets, Services, and Deployments. It also covers common troubleshooting techniques, networking checks, debugging commands, rollout management, and resource deletion.

2. Kubernetes Architecture
A Kubernetes cluster consists of:
Control Plane
Worker Nodes
Pods
Services
Deployments
ReplicaSets
ConfigMaps
Secrets
Volumes
Example Architecture
                Kubernetes Cluster

        +-----------------------------+
        |        Control Plane        |
        | Scheduler                   |
        | API Server                  |
        | Controller Manager          |
        +-------------+---------------+
                      |
          --------------------------
          |                        |
      Worker Node             Worker Node
          |                        |
      +--------+               +--------+
      | Pod    |               | Pod    |
      | MySQL  |               | App    |
      +--------+               +--------+

3. Kubernetes Resources
ConfigMap
Stores non-sensitive configuration.
Example
Database Host
Port
Application Name
Commands
kubectl get configmaps
kubectl describe configmap mysql-config

Secret
Stores sensitive data.
Examples
Database Password
JWT Secret
API Keys
Commands
kubectl get secrets
kubectl get secret mysql-secret -o yaml

Service
Provides networking between Pods.
Instead of connecting to a Pod IP
10.244.0.5
Applications connect to
mysql-service
Commands
kubectl get svc
kubectl describe service mysql-service

Deployment
Manages Pods.
Responsibilities
Creates Pods
Restarts failed Pods
Rolling Updates
Scaling
Commands
kubectl get deployments
kubectl describe deployment mysql-deployment

ReplicaSet
Ensures desired number of Pods exist.
Commands
kubectl get rs

Pod
Smallest deployable unit.
Commands
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>

4. Deployment Order
Validate YAML
kubectl apply --dry-run=client -f app-configmap.yaml
kubectl apply --dry-run=client -f app-secret.yaml
kubectl apply --dry-run=client -f mysql-configmap.yaml
kubectl apply --dry-run=client -f mysql-secret.yaml
kubectl apply --dry-run=client -f mysql-service.yaml
kubectl apply --dry-run=client -f mysql-deployment.yaml
kubectl apply --dry-run=client -f app-deployment.yaml
Deploy Resources
kubectl apply -f app-configmap.yaml
kubectl apply -f app-secret.yaml
kubectl apply -f mysql-configmap.yaml
kubectl apply -f mysql-secret.yaml
kubectl apply -f mysql-service.yaml
kubectl apply -f mysql-deployment.yaml
kubectl apply -f app-deployment.yaml
Why this order?
ConfigMaps
Secrets
Services
Database
Application

5. Checking Resources
kubectl get configmap,secret,svc,deploy,pods -o wide
Individual Resources
kubectl get pods
kubectl get deployments
kubectl get rs
kubectl get svc
kubectl get configmaps
kubectl get secrets

6. Inspecting Resources
Deployment
kubectl describe deployment my-app
kubectl describe deployment mysql-deployment
Service
kubectl describe service mysql-service
Pod
kubectl describe pod <pod-name>

7. Logs
kubectl logs deployment/mysql-deployment
kubectl logs deployment/my-app
kubectl logs <pod-name>
Useful for
Application errors
MySQL startup
CrashLoopBackOff

8. Environment Variables
Inside App Pod
kubectl exec -it deploy/my-app -- sh -c "env | sort | grep -E 'DB_|APP_|JWT'"
Purpose
Verify
DB_HOST
DB_PORT
JWT_SECRET

9. Rollout
Check deployment progress
kubectl rollout status deployment/mysql-deployment
kubectl rollout status deployment/my-app

10. Watching Pods
kubectl get pods -w
Shows live changes
Pending
↓
ContainerCreating
↓
Running
↓
Ready

11. Troubleshooting Events
kubectl get events --sort-by=.lastTimestamp
Useful errors
FailedMount
BackOff
OOMKilled
ImagePullBackOff
CrashLoopBackOff

12. Debugging Pods
Describe
kubectl describe pod <pod-name>
Logs
kubectl logs <pod-name>
Exec
kubectl exec -it <pod-name> -- sh

13. DNS Testing
Inside App Pod
kubectl exec -it deployment/my-app -- nslookup mysql-service
Purpose
Checks Kubernetes DNS.
Expected
mysql-service
↓

10.x.x.x

14. Port Connectivity
kubectl exec -it deployment/my-app -- nc -zv mysql-service 3306
Purpose
Checks if MySQL accepts TCP connections.
Success
Connection succeeded
Failure
Connection refused

15. MySQL Client Pod
Start temporary Pod
kubectl run mysql-client \
--image=mysql:8.0 \
-it \
--rm \
--restart=Never \
-- bash
Inside
mysql -h mysql-service -u appuser -p

16. Port Forwarding
kubectl port-forward service/mysql-service 3307:3306
If
address already in use
Another process already occupies local port 3306.
Check
sudo ss -tulpn | grep 3306

17. Readiness Probe
Purpose
Determines whether the Pod is ready to receive traffic.
Incorrect
command:
- mysql
- -u
- root
- -p$(MYSQL_ROOT_PASSWORD)
Reason
Environment variables are not expanded.
Correct
command:
- sh
- -c
- mysqladmin ping -h localhost -uroot -p"$MYSQL_ROOT_PASSWORD"

18. Liveness Probe
Purpose
Detects unhealthy containers.
Recommended
command:
- sh
- -c
- mysqladmin ping -h localhost -uroot -p"$MYSQL_ROOT_PASSWORD"

19. Removing Readiness Probe
kubectl patch deployment mysql-deployment \
-p '{
"spec":{
"template":{
"spec":{
"containers":[
{
"name":"mysql",
"readinessProbe":null
}
]
}
}
}
}'
Effect
Updates Deployment
Creates new ReplicaSet
Removes readiness probe
Triggers rolling update

20. ReplicaSets
View
kubectl get rs
Delete old ReplicaSet
kubectl delete rs <replicaset-name>

21. Deleting Resources
Pod
kubectl delete pod <pod-name>
Deployment
kubectl delete deployment mysql-deployment
Service
kubectl delete svc mysql-service
ConfigMap
kubectl delete configmap mysql-config
Secret
kubectl delete secret mysql-secret
ReplicaSet
kubectl delete rs <name>
Delete all manifests
kubectl delete -f .
Delete everything in namespace
kubectl delete all --all
kubectl delete configmap --all
kubectl delete secret --all

22. Common Errors
Pod Running but Not Ready
Reason
Readiness Probe failed.

Connection Refused
Possible causes
Service has no endpoints
MySQL not Ready
Wrong port

Access Denied
Reason
Wrong username/password or incorrect readiness probe.

ImagePullBackOff
Reason
Image unavailable or registry authentication failed.

CrashLoopBackOff
Reason
Application repeatedly crashes.

Address Already in Use
Reason
Local port already occupied.
Use another port
kubectl port-forward service/mysql-service 3307:3306

23. Useful Commands
Cluster
kubectl cluster-info
kubectl get nodes
Resources
kubectl get pods
kubectl get deployments
kubectl get rs
kubectl get svc
kubectl get configmaps
kubectl get secrets
Debug
kubectl describe pod <pod>
kubectl logs <pod>
kubectl exec -it <pod> -- sh
Networking
nslookup mysql-service
nc -zv mysql-service 3306
Rollout
kubectl rollout status deployment/mysql-deployment
Events
kubectl get events --sort-by=.lastTimestamp

24. Complete Workflow
Create ConfigMap
        │
        ▼
Create Secret
        │
        ▼
Create Service
        │
        ▼
Deploy MySQL
        │
        ▼
MySQL Ready
        │
        ▼
Deploy Application
        │
        ▼
Verify Resources
        │
        ▼
Check Logs
        │
        ▼
Check Events
        │
        ▼
DNS Test
        │
        ▼
Port Test
        │
        ▼
Application Connected to MySQL

25. Key Learnings
Validate manifests before applying.
Create ConfigMaps and Secrets before Deployments.
Services provide stable networking between Pods.
Deployments manage ReplicaSets and Pods.
Readiness probes control whether a Pod receives traffic.
Liveness probes restart unhealthy containers.
kubectl describe and kubectl logs are the primary troubleshooting tools.
Use kubectl exec to inspect a running container.
Use nslookup to verify Kubernetes DNS.
Use nc to test TCP connectivity.
Use kubectl rollout status to monitor deployments.
Use kubectl patch to modify live resources without reapplying the entire manifest.

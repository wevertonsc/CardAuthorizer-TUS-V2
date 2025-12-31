# Card Authorizer - Docker & Kubernetes

## Overview

Complete deployment of the Card Authorizer application in Kubernetes with:
- **3 Pods** of the application (high availability)
- **MySQL** persistent
- **ELK Stack** (Elasticsearch, Logstash, Kibana)
- **Auto-scaling** (HPA)
- **Health checks** and monitoring
- **Centralized logs** in Kibana

---

## Prerequisites

### Required Tools:

| Tool | Version | Link |
|------|---------|------|
| Docker | 20.10+ | https://docs.docker.com/get-docker/ |
| Kubernetes | 1.25+ | https://kubernetes.io/docs/tasks/tools/ |
| kubectl | 1.25+ | Installed with Kubernetes |
| Minikube (local) | Latest | https://minikube.sigs.k8s.io/docs/start/ |

### Verify Installation:

```bash
docker --version
kubectl version --client
minikube version  # If using Minikube
```

---

## Quick Start

### Option 1: Automatic Deploy (Recommended)

```bash
# 1. Build Docker image
docker build -t card-authorizer:latest .

# 2. Complete deploy
chmod +x deploy-k8s.sh
./deploy-k8s.sh
```

**Done!** The application will be running with 3 pods.

---

### Option 2: Manual Deploy

```bash
# 1. Build image
docker build -t card-authorizer:latest .

# 2. Apply manifests in order
kubectl apply -f k8s/00-namespace.yaml
kubectl apply -f k8s/01-configmap.yaml
kubectl apply -f k8s/02-secrets.yaml
kubectl apply -f k8s/03-mysql-init-configmap.yaml
kubectl apply -f k8s/03-mysql.yaml

# Wait for MySQL to be ready
kubectl wait --for=condition=ready pod -l app=mysql -n card-authorizer --timeout=300s

# 3. Deploy ELK Stack
kubectl apply -f k8s/04-elasticsearch.yaml
kubectl wait --for=condition=ready pod -l app=elasticsearch -n card-authorizer --timeout=300s

kubectl apply -f k8s/05-logstash.yaml
kubectl apply -f k8s/06-kibana.yaml

# 4. Deploy application (3 pods)
kubectl apply -f k8s/07-card-authorizer.yaml

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=card-authorizer -n card-authorizer --timeout=300s
```

---

## Verify Status

### View All Pods:

```bash
kubectl get pods -n card-authorizer
```

**Expected:**
```
NAME                               READY   STATUS    RESTARTS   AGE
card-authorizer-xxxxx-xxxxx        1/1     Running   0          2m
card-authorizer-xxxxx-xxxxx        1/1     Running   0          2m
card-authorizer-xxxxx-xxxxx        1/1     Running   0          2m
elasticsearch-xxxxx-xxxxx          1/1     Running   0          5m
kibana-xxxxx-xxxxx                 1/1     Running   0          4m
logstash-xxxxx-xxxxx               1/1     Running   0          4m
mysql-xxxxx-xxxxx                  1/1     Running   0          6m
```

---

### View Services:

```bash
kubectl get services -n card-authorizer
```

**Expected:**
```
NAME                        TYPE        CLUSTER-IP       PORT(S)
card-authorizer-service     NodePort    10.xxx.xxx.xxx   8080:30080/TCP
elasticsearch-service       ClusterIP   10.xxx.xxx.xxx   9200/TCP
kibana-service              NodePort    10.xxx.xxx.xxx   5601:30561/TCP
logstash-service            ClusterIP   10.xxx.xxx.xxx   5000/TCP
mysql-service               ClusterIP   10.xxx.xxx.xxx   3306/TCP
```

---

### View Logs:

```bash
# Logs from all application pods
kubectl logs -f -l app=card-authorizer -n card-authorizer

# Logs from specific pod
kubectl logs -f card-authorizer-xxxxx-xxxxx -n card-authorizer

# MySQL logs
kubectl logs -f -l app=mysql -n card-authorizer

# Elasticsearch logs
kubectl logs -f -l app=elasticsearch -n card-authorizer
```

---

## Access Application

### Via NodePort (Minikube):

```bash
# Get Minikube IP
minikube ip
# Example: 192.168.49.2

# Access application
curl http://192.168.49.2:30080/actuator/health

# Access Kibana
open http://192.168.49.2:30561
```

---

### Via Port-Forward:

```bash
# API (port 8080)
kubectl port-forward svc/card-authorizer-service 8080:8080 -n card-authorizer

# Kibana (port 5601)
kubectl port-forward svc/kibana-service 5601:5601 -n card-authorizer

# MySQL (port 3306)
kubectl port-forward svc/mysql-service 3306:3306 -n card-authorizer
```

**Access:**
- API: http://localhost:8080
- Kibana: http://localhost:5601
- MySQL: localhost:3306

---

### Via Minikube Service:

```bash
# Open API in browser
minikube service card-authorizer-service -n card-authorizer

# Open Kibana in browser
minikube service kibana-service -n card-authorizer
```

---

## Test API

### Health Check:

```bash
# Via port-forward
curl http://localhost:8080/actuator/health

# Via NodePort (replace with your Minikube IP)
curl http://192.168.49.2:30080/actuator/health
```

**Expected Response:**
```json
{
  "status": "UP"
}
```

---

### Card Operation:

```bash
curl -X POST http://localhost:8080/api/v1/operation \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

**Expected Response:**
```json
{
  "id": 6,
  "message": "SUCCESS"
}
```

---

### Query Card:

```bash
curl http://localhost:8080/api/v1/card/4532015112830366
```

---

## Kibana - View Logs

### 1. Access Kibana:

```bash
# Via port-forward
kubectl port-forward svc/kibana-service 5601:5601 -n card-authorizer

# Open browser
open http://localhost:5601
```

---

### 2. Configure Index Pattern:

1. In Kibana, go to **Management** → **Stack Management**
2. Click on **Index Patterns** → **Create index pattern**
3. Type: `card-authorizer-logs-*`
4. Click **Next step**
5. Select **@timestamp** as time field
6. Click **Create index pattern**

---

### 3. View Logs:

1. Go to **Discover**
2. Select index pattern `card-authorizer-logs-*`
3. View logs in real-time!

**Useful filters:**
- `log_level: ERROR` - View only errors
- `log_level: INFO` - View information
- `application: card-authorizer` - Application logs

---

## Useful Commands

### Scale Application:

```bash
# Scale to 5 pods
kubectl scale deployment card-authorizer --replicas=5 -n card-authorizer

# Verify
kubectl get pods -l app=card-authorizer -n card-authorizer
```

---

### Update Image:

```bash
# Rebuild image
docker build -t card-authorizer:v2 .

# Update deployment
kubectl set image deployment/card-authorizer \
  card-authorizer=card-authorizer:v2 -n card-authorizer

# Verify rollout
kubectl rollout status deployment/card-authorizer -n card-authorizer
```

---

### Rollback:

```bash
# View history
kubectl rollout history deployment/card-authorizer -n card-authorizer

# Rollback to previous version
kubectl rollout undo deployment/card-authorizer -n card-authorizer
```

---

### Access Pod:

```bash
# List pods
kubectl get pods -n card-authorizer

# Execute shell
kubectl exec -it card-authorizer-xxxxx-xxxxx -n card-authorizer -- /bin/sh

# View logs in real-time
kubectl logs -f card-authorizer-xxxxx-xxxxx -n card-authorizer
```

---

### Access MySQL:

```bash
# Port-forward
kubectl port-forward svc/mysql-service 3306:3306 -n card-authorizer

# Connect with MySQL client
mysql -h 127.0.0.1 -u root -p[password] card_authorizer

# Verify data
SELECT COUNT(*) FROM card;
```

---

## Auto-Scaling

The application uses **HorizontalPodAutoscaler** (HPA):

```yaml
minReplicas: 3
maxReplicas: 10
targetCPUUtilizationPercentage: 70
targetMemoryUtilizationPercentage: 80
```

**View status:**
```bash
kubectl get hpa -n card-authorizer
```

**Result:**
```
NAME                   REFERENCE                     TARGETS   MINPODS   MAXPODS   REPLICAS
card-authorizer-hpa    Deployment/card-authorizer    45%/70%   3         10        3
```

---

## Persistence

### Persistent Volumes:

| Volume | Size | Used By |
|--------|------|---------|
| mysql-pvc | 5Gi | MySQL data |
| elasticsearch-pvc | 5Gi | Elasticsearch data |

**View PVCs:**
```bash
kubectl get pvc -n card-authorizer
```

**Data persists between restarts!**

---

## Cleanup

### Remove Everything:

```bash
chmod +x cleanup-k8s.sh
./cleanup-k8s.sh
```

Or manually:

```bash
# Delete namespace (removes everything)
kubectl delete namespace card-authorizer

# Verify
kubectl get all -n card-authorizer
```

---

## File Structure

```
.
├── Dockerfile                          # Multi-stage build
├── deploy.sh                           # Automatic deploy script
├── cleanup.sh                          # Cleanup script
├── k8s/
│   ├── 00-namespace.yaml              # Namespace
│   ├── 01-configmap.yaml              # Application configuration
│   ├── 02-secrets.yaml                # Passwords
│   ├── 03-mysql-init-configmap.yaml   # SQL init
│   ├── 03-mysql.yaml                  # MySQL deployment
│   ├── 04-elasticsearch.yaml          # Elasticsearch
│   ├── 05-logstash.yaml               # Logstash
│   ├── 06-kibana.yaml                 # Kibana
│   ├── 07-card-authorizer.yaml        # App (3 pods + HPA)
│   └── 08-ingress.yaml                # Ingress (optional)
└── README-DOCKER-K8S.md               # This file
```

---

## Troubleshooting

### Pods won't start:

```bash
# View events
kubectl describe pod <pod-name> -n card-authorizer

# View logs
kubectl logs <pod-name> -n card-authorizer

# View namespace events
kubectl get events -n card-authorizer --sort-by='.lastTimestamp'
```

---

### Image not found:

```bash
# If using Minikube, use internal docker
eval $(minikube docker-env)
docker build -t card-authorizer:latest .

# Verify
docker images | grep card-authorizer
```

---

### MySQL won't connect:

```bash
# Verify MySQL is running
kubectl get pods -l app=mysql -n card-authorizer

# View MySQL logs
kubectl logs -l app=mysql -n card-authorizer

# Test connection from inside pod
kubectl exec -it <card-authorizer-pod> -n card-authorizer -- \
  nc -zv mysql-service 3306
```

---

### Elasticsearch won't start:

```bash
# On Minikube, increase memory
minikube start --memory=8192 --cpus=4

# View logs
kubectl logs -l app=elasticsearch -n card-authorizer
```

---

## Cluster Resources

### Minimum Recommended Resources:

| Component | CPU | Memory |
|-----------|-----|--------|
| Card Authorizer (3x) | 750m | 1.5Gi |
| MySQL | 250m | 512Mi |
| Elasticsearch | 500m | 1Gi |
| Logstash | 250m | 512Mi |
| Kibana | 250m | 512Mi |
| **Total** | **2 CPU** | **4 GB RAM** |

---

### Configure Minikube:

```bash
# Start with adequate resources
minikube start --memory=8192 --cpus=4 --disk-size=20g

# Verify
kubectl top nodes
```

---

## Security

### Secrets:

Passwords are in Base64 in the `02-secrets.yaml` file:

```bash
# Decode password
echo "QXJrMG5pYzA=" | base64 -d
# Output: [password]
```

**For production:**
1. Use strong passwords
2. Use HashiCorp Vault or AWS Secrets Manager
3. Don't commit secrets to git!

---

## Kubernetes Features

- **3 Pods** (high availability)
- **Auto-scaling** (HPA)
- **Health checks** (liveness + readiness)
- **Rolling updates**
- **Persistent volumes**
- **ConfigMaps** and **Secrets**
- **Service discovery**
- **Load balancing**
- **Centralized logs** (ELK)
- **Monitoring ready** (Actuator)

---

## Next Steps

### For Production:

1. **Ingress Controller**
   ```bash
   kubectl apply -f k8s/08-ingress.yaml
   ```

2. **TLS/HTTPS**
   - Add certificates
   - Configure Cert-Manager

3. **Monitoring**
   - Prometheus
   - Grafana
   - Alertmanager

4. **CI/CD**
   - Jenkins
   - GitLab CI
   - ArgoCD

---

## Support

- **Email:** wevertonsc@gmail.com
- **Institution:** TUS - Technology University Shannon - Athlone
- **Course:** Object-Oriented Programming I

---

**Status:** Ready for Kubernetes Deployment with ELK Stack

# Card Authorizer - Complete Deployment Solution

## Overview

This package contains a complete production-ready deployment solution for the Card Authorizer application with three deployment options:

1. **Local MySQL** - Simple development setup
2. **Docker Compose** - Local testing with complete ELK stack
3. **Kubernetes** - Production deployment with 3 pods, auto-scaling, and ELK

---

## What's Included

### Application Code
- **CardAuthorizer_TUS_V2_FIXED.zip** - Complete Java Spring Boot application
  - 104 passing tests
  - MySQL integration
  - RESTful API
  - Health checks
  - Actuator metrics

### Docker & Kubernetes
- **Card-Authorizer-K8s-Docker.zip** - Complete containerization package
  - Multi-stage Dockerfile
  - Docker Compose configuration
  - 9 Kubernetes manifests
  - Deployment scripts
  - Logstash configuration

### Documentation
- **README-MASTER.md** - Main navigation guide
- **README-DOCKER-K8S.md** - Complete Kubernetes guide
- **README-ELK.md** - ELK Stack configuration
- **README-DOCKER-COMPOSE.md** - Docker Compose guide
- **README-MYSQL.md** - Local MySQL setup

---

## Quick Start Options

### Option 1: Local MySQL (2 minutes)

```bash
# 1. Initialize database
mysql -u root -p < mysql_init_database.sql

# 2. Run application
mvn spring-boot:run

# 3. Test
curl http://localhost:8080/actuator/health
```

**Best for:** Development and debugging

---

### Option 2: Docker Compose (10 minutes)

```bash
# 1. Extract files
unzip Card-Authorizer-K8s-Docker.zip

# 2. Start everything
docker-compose up -d

# 3. Access
# API: http://localhost:8080
# Kibana: http://localhost:5601
```

**Best for:** Local testing with complete stack

---

### Option 3: Kubernetes (30 minutes)

```bash
# 1. Extract files
unzip Card-Authorizer-K8s-Docker.zip

# 2. Build image
docker build -t card-authorizer:latest .

# 3. Deploy
chmod +x deploy-k8s.sh
./deploy-k8s.sh

# 4. Verify
kubectl get pods -n card-authorizer
```

**Best for:** Production deployment

---

## Architecture

### Application Stack
```
┌─────────────────────┐
│  Card Authorizer    │  (Spring Boot 3.2.0)
│  (3 Pods)           │  (Java 17)
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  MySQL 8.0          │  (Persistent Storage)
│  Database           │  (5Gi Volume)
└─────────────────────┘
```

### Monitoring Stack (ELK)
```
┌─────────────────────┐
│  Application Logs   │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Logstash           │  (Log Parser)
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Elasticsearch      │  (Log Storage)
│  (5Gi Volume)       │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Kibana             │  (Visualization)
└─────────────────────┘
```

---

## Kubernetes Features

### High Availability
- **3 Pods** minimum
- **Load Balancing** across pods
- **Auto-scaling** (3-10 pods)
- **Rolling updates** with zero downtime
- **Health checks** (liveness & readiness)

### Persistence
- MySQL data: 5Gi persistent volume
- Elasticsearch data: 5Gi persistent volume
- Data survives pod restarts

### Monitoring
- Centralized logging with ELK
- Real-time log search in Kibana
- Metrics via Spring Actuator
- Health endpoints

---

## Resource Requirements

### Minimum (Local MySQL)
- CPU: 1 core
- RAM: 2 GB
- Disk: 1 GB

### Recommended (Docker Compose)
- CPU: 2-4 cores
- RAM: 8 GB
- Disk: 10 GB

### Production (Kubernetes)
- CPU: 4-8 cores
- RAM: 16 GB
- Disk: 50 GB
- Kubernetes cluster (Minikube or cloud)

---

## Component Details

### Application (Card Authorizer)
- **Language:** Java 17
- **Framework:** Spring Boot 3.2.0
- **Build Tool:** Maven
- **Database:** MySQL 8.0
- **Tests:** 104 unit & integration tests
- **Coverage:** >30% (JaCoCo)

### API Endpoints
- `POST /api/v1/operation` - Process card operation
- `GET /api/v1/card/{number}` - Query card details
- `GET /actuator/health` - Health check
- `GET /actuator/metrics` - Application metrics

### Test Cards (11 available)
```
Visa:       4532015112830366 (CVV: 123, Balance: $5,000)
Mastercard: 5425233430109903 (CVV: 654, Balance: $3,000)
Amex:       378282246310005  (CVV: 1234, Balance: $20,000)
Discover:   6011111111111117 (CVV: 222, Balance: $4,500)
```

---

## Kubernetes Manifests

### Core Resources
1. **00-namespace.yaml** - Isolated namespace
2. **01-configmap.yaml** - Application configuration
3. **02-secrets.yaml** - Passwords (Base64)
4. **03-mysql-init-configmap.yaml** - Database init script
5. **03-mysql.yaml** - MySQL deployment + PVC

### ELK Stack
6. **04-elasticsearch.yaml** - Elasticsearch + PVC
7. **05-logstash.yaml** - Logstash + pipeline config
8. **06-kibana.yaml** - Kibana UI

### Application
9. **07-card-authorizer.yaml** - Application deployment
   - 3 replicas
   - HorizontalPodAutoscaler (3-10 pods)
   - Health checks
   - Resource limits

### Networking (Optional)
10. **08-ingress.yaml** - Ingress controller config

---

## Testing

### API Tests (via Postman)
21 test requests included:
- 4 successful operations
- 7 error scenarios
- 5 card queries
- 5 quick reference tests

### Health Check
```bash
curl http://localhost:8080/actuator/health
```

Expected response:
```json
{
  "status": "UP"
}
```

### Sample Operation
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

---

## Monitoring & Logging

### Access Kibana
```bash
# Via port-forward
kubectl port-forward svc/kibana-service 5601:5601 -n card-authorizer

# Via NodePort (Minikube)
minikube service kibana-service -n card-authorizer
```

### Configure Logs
1. Create index pattern: `card-authorizer-logs-*`
2. Select timestamp field: `@timestamp`
3. View logs in Discover

### Useful Queries
```
log_level: "ERROR"                    # View errors only
log_level: "INFO"                     # View info logs
log_message: "Operation completed"    # View operations
```

---

## Scaling

### Manual Scaling
```bash
kubectl scale deployment card-authorizer --replicas=5 -n card-authorizer
```

### Auto-Scaling (HPA)
- Minimum: 3 pods
- Maximum: 10 pods
- CPU threshold: 70%
- Memory threshold: 80%

```bash
# View HPA status
kubectl get hpa -n card-authorizer
```

---

## Maintenance

### View Logs
```bash
# All application pods
kubectl logs -f -l app=card-authorizer -n card-authorizer

# Specific pod
kubectl logs -f <pod-name> -n card-authorizer
```

### Update Application
```bash
# Rebuild image
docker build -t card-authorizer:v2 .

# Update deployment
kubectl set image deployment/card-authorizer \
  card-authorizer=card-authorizer:v2 -n card-authorizer

# Monitor rollout
kubectl rollout status deployment/card-authorizer -n card-authorizer
```

### Rollback
```bash
# Rollback to previous version
kubectl rollout undo deployment/card-authorizer -n card-authorizer
```

---

## Cleanup

### Docker Compose
```bash
docker-compose down -v
```

### Kubernetes
```bash
chmod +x cleanup-k8s.sh
./cleanup-k8s.sh
```

Or manually:
```bash
kubectl delete namespace card-authorizer
```

---

## Troubleshooting

### Pods Not Starting
```bash
kubectl describe pod <pod-name> -n card-authorizer
kubectl logs <pod-name> -n card-authorizer
kubectl get events -n card-authorizer
```

### Connection Issues
```bash
# Test MySQL connection
kubectl exec -it <app-pod> -n card-authorizer -- nc -zv mysql-service 3306

# Test Elasticsearch
kubectl exec -it <app-pod> -n card-authorizer -- nc -zv elasticsearch-service 9200
```

### Resource Issues
```bash
# View resource usage
kubectl top pods -n card-authorizer
kubectl top nodes

# Increase Minikube resources
minikube start --memory=8192 --cpus=4
```

---

## Documentation Map

### Getting Started
- **README-MASTER.md** - Start here for navigation
- **README-MYSQL.md** - Quick local setup

### Docker
- **README-DOCKER-COMPOSE.md** - Docker Compose guide

### Kubernetes
- **README-DOCKER-K8S.md** - Complete K8s deployment
- **README-ELK.md** - ELK Stack configuration

---

## Support

- **Email:** wevertonsc@gmail.com
- **Institution:** TUS - Technology University Shannon - Athlone
- **Course:** Object-Oriented Programming I
- **Date:** December 2025

---

## Checklist

### Before Starting
- [ ] Read README-MASTER.md
- [ ] Choose deployment option
- [ ] Verify prerequisites installed

### Local MySQL
- [ ] MySQL installed
- [ ] Database initialized
- [ ] Application running
- [ ] Tests passing (104/104)

### Docker Compose
- [ ] Docker installed
- [ ] Images pulled
- [ ] Containers running
- [ ] Kibana accessible

### Kubernetes
- [ ] kubectl installed
- [ ] Cluster available
- [ ] Image built
- [ ] Manifests applied
- [ ] 3 pods running
- [ ] Services accessible
- [ ] ELK configured

---

## Key Features Summary

**Application**
- RESTful API
- Card validation (Luhn algorithm)
- MySQL persistence
- Spring Boot Actuator
- Comprehensive testing

**Deployment**
- Multi-stage Docker build
- Kubernetes orchestration
- Auto-scaling (HPA)
- Health checks
- Rolling updates

**Monitoring**
- Centralized logging (ELK)
- Real-time log search
- Log retention policies
- Visual dashboards
- Metrics collection

**High Availability**
- Multiple pod replicas
- Load balancing
- Persistent storage
- Automatic failover
- Zero-downtime updates

---

**Status:** Production-Ready Deployment Solution

All documentation is in English without emojis for professional use.

# Card Authorizer - Deployment Guide

## Complete Overview

This repository contains **4 deployment options** for the Card Authorizer application:

1. **Local MySQL** - Simple development
2. **Docker Compose** - Complete local testing with ELK
3. **Docker Swarm** - Production-lite with 3 replicas + ELK (simpler than K8s)
4. **Kubernetes** - Production with 3 pods + ELK + Advanced auto-scaling

---

## File Structure

```
card-authorizer/
├── Dockerfile                           # Application container
├── docker-compose.yml                   # Complete stack (Docker)
├── deploy.sh                            # Automatic K8s deploy
├── cleanup.sh                           # K8s cleanup
│
├── k8s/                                 # Kubernetes manifests
│   ├── 00-namespace.yaml                # Namespace
│   ├── 01-configmap.yaml                # Application config
│   ├── 02-secrets.yaml                  # Passwords
│   ├── 03-mysql-init-configmap.yaml     # Init SQL
│   ├── 03-mysql.yaml                    # MySQL deployment
│   ├── 04-elasticsearch.yaml            # Elasticsearch
│   ├── 05-logstash.yaml                 # Logstash
│   ├── 06-kibana.yaml                   # Kibana
│   ├── 07-card-authorizer.yaml          # App (3 pods + HPA)
│   └── 08-ingress.yaml                  # Ingress (optional)
│
├── logstash/                            # Logstash configuration
│   ├── logstash.conf                    # Pipeline
│   └── logstash.yml                     # Settings
│
├── src/                                 # Java source code
│   ├── main/
│   │   ├── java/                        # Java code
│   │   └── resources/
│   │       ├── application.properties   # Dev/prod config
│   │       └── data.sql                 # Initial data
│   └── test/
│       └── resources/
│           └── application.properties   # Test config
│
└── Documentation/
    ├── README-MYSQL.md                  # Local MySQL setup
    ├── README-DOCKER-COMPOSE.md         # Docker Compose guide
    ├── README-DOCKER-K8S.md             # Kubernetes guide
    ├── README-ELK.md                    # ELK Stack guide
    └── This file (README-MASTER.md)
```

---

## Choose Your Option

### Option 1: Local MySQL (Development)

**For:** Quick local development  
**Complexity:** Very Easy  
**Setup Time:** 2 minutes

```bash
# 1. Initialize MySQL
mysql -u root -p < mysql_init_database.sql

# 2. Run application
mvn spring-boot:run

# 3. Test
curl http://localhost:8080/actuator/health
```

Complete Guide: `README-MYSQL.md`

---

### Option 2: Docker Compose (Local Testing with ELK)

**For:** Test complete stack locally  
**Complexity:** Easy  
**Setup Time:** 5-10 minutes

```bash
# 1. Start everything
docker-compose up -d

# 2. Wait (~2 minutes)
docker-compose ps

# 3. Access
# API: http://localhost:8080
# Kibana: http://localhost:5601
```

**Includes:**
- Card Authorizer (1 container)
- MySQL
- Elasticsearch
- Logstash
- Kibana

Complete Guide: `README-DOCKER-COMPOSE.md`

---

### Option 3: Docker Swarm (Production-Lite)

**For:** Production deployment with simpler orchestration  
**Complexity:** Moderate  
**Setup Time:** 15-20 minutes

```bash
# 1. Build image
docker build -t card-authorizer:latest .

# 2. Deploy stack
chmod +x deploy-swarm.sh
./deploy-swarm.sh

# 3. Verify
docker service ls
```

**Includes:**
- **3 Replicas** Card Authorizer (load balanced)
- MySQL with persistent storage
- Elasticsearch (centralized logging)
- Logstash (log processing)
- Kibana (visualization)
- **Built-in load balancing**
- **Rolling updates**
- **Auto-recovery**
- Swarm Visualizer (cluster UI)

Complete Guide: `README-DOCKER-SWARM.md`

---

### Option 4: Kubernetes (Production)

**For:** Production, high availability  
**Complexity:** Advanced  
**Setup Time:** 15-30 minutes

```bash
# 1. Build image
docker build -t card-authorizer:latest .

# 2. Complete deploy
chmod +x deploy-k8s.sh
./deploy-k8s.sh

# 3. Verify
kubectl get pods -n card-authorizer
```

**Includes:**
- **3 Pods** Card Authorizer (high availability)
- Persistent MySQL
- Cluster-ready Elasticsearch
- Logstash
- Kibana
- **Auto-scaling** (HPA)
- **Health checks**
- **Load balancing**

Complete Guide: `README-DOCKER-K8S.md`  
ELK Guide: `README-ELK.md`

---

## Comparison

| Feature | Local MySQL | Docker Compose | Docker Swarm | Kubernetes |
|---------|-------------|----------------|--------------|------------|
| Setup | 2 min | 5-10 min | 15-20 min | 15-30 min |
| Complexity | Very Easy | Easy | Moderate | Advanced |
| Pods/Containers | 0 | 5 | 6+ | 7+ |
| High Availability | No | No | Yes | Yes |
| Auto-scaling | No | No | Manual | Automatic |
| ELK Stack | No | Yes | Yes | Yes |
| Load Balancing | No | No | Built-in | Built-in |
| Multi-node | No | No | Yes | Yes |
| Production | No | Limited | Yes | Yes |
| Development | Yes | Yes | Limited | Limited |

---

## Quick Start by Scenario

### Scenario 1: "I want to test quickly"

```bash
# Option 1: Local MySQL
mvn spring-boot:run
```

See: `README-MYSQL.md`

---

### Scenario 2: "I want to see logs in Kibana"

```bash
# Option 2: Docker Compose
docker-compose up -d
open http://localhost:5601
```

See: `README-DOCKER-COMPOSE.md` + `README-ELK.md`

---

### Scenario 3: "I need production with simpler setup than K8s"

```bash
# Option 3: Docker Swarm
./deploy-swarm.sh
docker service ls
```

See: `README-DOCKER-SWARM.md`

---

### Scenario 4: "I need production with 3 pods and advanced features"

```bash
# Option 3: Kubernetes
./deploy-k8s.sh
kubectl get pods -n card-authorizer
```

See: `README-DOCKER-K8S.md`

---

## Features by Option

### Local MySQL
- Fast for development
- No container overhead
- Ideal for debugging

### Docker Compose
- Complete stack in minutes
- Integrated ELK Stack
- Centralized logs
- Easy to reset (`docker-compose down -v`)

### Docker Swarm
- **3 Replicas** (high availability)
- **Built-in load balancing**
- **Rolling updates** without downtime
- **Auto-recovery** on failures
- Native Docker orchestration
- Simpler than Kubernetes
- Multi-node support
- **Production-ready**

### Kubernetes
- **3 Pods** (high availability)
- Automatic **auto-scaling**
- **Rolling updates** without downtime
- Automatic **health checks**
- Native **load balancing**
- **Data persistence**
- **Monitoring ready**
- **Production-grade**

---

## Available Guides

### Setup & Deployment:
1. **README-MYSQL.md** - Local MySQL setup (2 min)
2. **README-DOCKER-COMPOSE.md** - Complete Docker Compose (10 min)
3. **README-DOCKER-SWARM.md** - Docker Swarm deployment (20 min)
4. **README-DOCKER-K8S.md** - Kubernetes deployment (30 min)

### ELK Stack:
4. **README-ELK.md** - Configure and use ELK
   - Elasticsearch
   - Logstash
   - Kibana
   - Queries and visualizations

---

## Test Each Option

### Test Local MySQL:

```bash
# 1. Setup
mysql -u root -p < mysql_init_database.sql
mvn spring-boot:run

# 2. Test
curl http://localhost:8080/api/v1/card/4532015112830366
```

---

### Test Docker Compose:

```bash
# 1. Setup
docker-compose up -d

# 2. Wait
sleep 60

# 3. Test API
curl http://localhost:8080/actuator/health

# 4. Test Kibana
open http://localhost:5601

# 5. Generate logs
for i in {1..5}; do
  curl -X POST http://localhost:8080/api/v1/operation \
    -H "Content-Type: application/json" \
    -d '{"name":"John Doe","number":"4532015112830366","expiration":"12/2027","cvv":"123","email":"john.doe@example.com","brand":"Visa","type":"PURCHASE","value":100.00}'
done

# 6. View logs in Kibana
# Discover → card-authorizer-logs-*
```

---

### Test Docker Swarm:

```bash
# 1. Setup
docker build -t card-authorizer:latest .
./deploy-swarm.sh

# 2. Verify services (should have 6)
docker service ls

# 3. Get node IP
docker node inspect self --format '{{.Status.Addr}}'

# 4. Test API (replace NODE_IP)
curl http://NODE_IP:8080/actuator/health

# 5. View logs from all 3 replicas
docker service logs -f card-authorizer_card-authorizer

# 6. Scale manually
docker service scale card-authorizer_card-authorizer=5

# 7. Kibana
open http://NODE_IP:5601

# 8. Swarm Visualizer
open http://NODE_IP:8081
```

---

### Test Kubernetes:

```bash
# 1. Setup
docker build -t card-authorizer:latest .
./deploy-k8s.sh

# 2. Verify pods (should have 3)
kubectl get pods -n card-authorizer | grep card-authorizer

# 3. Port-forward
kubectl port-forward svc/card-authorizer-service 8080:8080 -n card-authorizer

# 4. Test
curl http://localhost:8080/actuator/health

# 5. View logs from all pods
kubectl logs -f -l app=card-authorizer -n card-authorizer

# 6. Scale
kubectl scale deployment card-authorizer --replicas=5 -n card-authorizer

# 7. Kibana
kubectl port-forward svc/kibana-service 5601:5601 -n card-authorizer
open http://localhost:5601
```

---

## General Troubleshooting

### Application won't start:

```bash
# View detailed logs
mvn spring-boot:run -X

# Or in Docker
docker-compose logs -f card-authorizer

# Or in Kubernetes
kubectl logs -f deployment/card-authorizer -n card-authorizer
```

---

### MySQL won't connect:

```bash
# Test local
mysql -h 127.0.0.1 -u root -p[password] card_authorizer

# Test Docker
docker-compose exec mysql mysql -u root -p[password] card_authorizer

# Test Kubernetes
kubectl port-forward svc/mysql-service 3306:3306 -n card-authorizer
mysql -h 127.0.0.1 -u root -p[password] card_authorizer
```

---

### Ports in use:

```bash
# Check what's using the port
lsof -i :8080
lsof -i :3306
lsof -i :5601

# Kill process
kill -9 <PID>
```

---

## Required Resources

### Minimum (Local MySQL):
- CPU: 1 core
- RAM: 2 GB
- Disk: 1 GB

### Recommended (Docker Compose):
- CPU: 2-4 cores
- RAM: 8 GB
- Disk: 10 GB

### Production (Kubernetes):
- CPU: 4-8 cores
- RAM: 16 GB
- Disk: 50 GB
- Kubernetes cluster

---

## Learn More

### Official Documentation:
- **Spring Boot:** https://spring.io/projects/spring-boot
- **Docker:** https://docs.docker.com/
- **Kubernetes:** https://kubernetes.io/docs/
- **ELK Stack:** https://www.elastic.co/guide/

### Next Steps:
1. Understand architecture (read README-MASTER.md)
2. Local setup (read README-MYSQL.md)
3. Test with Docker (read README-DOCKER-COMPOSE.md)
4. Deploy on K8s (read README-DOCKER-K8S.md)
5. Configure ELK (read README-ELK.md)

---

## Support

- **Email:** wevertonsc@gmail.com
- **Institution:** TUS - Technology University Shannon - Athlone
- **Course:** Object-Oriented Programming I

---

## Complete Checklist

### To Start:
-  Read this README (navigation)
-  Choose deployment option
-  Read specific README
-  Execute setup
-  Test API
-  (Optional) Configure ELK

### Local MySQL:
-  MySQL installed
-  Database created
-  Application running
-  API responding

### Docker Compose:
-  Docker installed
-  docker-compose up executed
-  All containers running
-  API responding
-  Kibana accessible

### Docker Swarm:
-  Docker Swarm initialized
-  Image built
-  deploy-swarm.sh executed
-  All services running (6/6)
-  3 replicas of application
-  Services accessible
-  Kibana configured
-  Visualizer accessible

### Kubernetes:
-  Kubectl installed
-  Cluster available
-  Image built
-  deploy.sh executed
-  3 pods running
Services accessible
-  Kibana configured

---

## Final Goal

Have the **Card Authorizer** application running with:
- High availability (3 replicas/pods)
- Auto-scaling (K8s) or Manual scaling (Swarm)
- Centralized logs (ELK)
- Monitoring
- Production-ready

**Choose your path:**
- **Simple production** → Docker Swarm
- **Advanced production** → Kubernetes
- **Local development** → MySQL or Docker Compose


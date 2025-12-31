# Card Authorizer - Docker Swarm

## Overview

Docker Swarm deployment for the Card Authorizer application with native orchestration capabilities, serving as an alternative to Kubernetes.

**Complete Stack:**
- Card Authorizer (3 replicas with load balancing)
- MySQL (persistent storage)
- Elasticsearch (centralized storage)
- Logstash (log processing)
- Kibana (visualization)
- Swarm Visualizer (cluster monitoring)

---

## Why Docker Swarm?

### Advantages over Kubernetes
- **Simpler setup** - Single command to initialize
- **Native Docker integration** - Uses familiar Docker commands
- **Lower resource usage** - Lighter than Kubernetes
- **Built-in load balancing** - No extra configuration needed
- **Easy scaling** - Simple scale commands
- **Faster deployment** - Quicker than K8s for small clusters

### Advantages over Docker Compose
- **Multi-node support** - Deploy across multiple machines
- **High availability** - Service redundancy
- **Auto-scaling** - Built-in service scaling
- **Rolling updates** - Zero-downtime deployments
- **Health checks** - Automatic service recovery
- **Load balancing** - Distributed across replicas

---

## Prerequisites

### Required
- **Docker** 20.10+ with Swarm mode
- **Docker Compose** 1.27+ (for stack file syntax)
- **2-4 CPU cores**
- **8 GB RAM** minimum
- **20 GB disk space**

### Verify Installation

```bash
docker --version
docker info | grep Swarm
```

Expected: `Swarm: active` or `Swarm: inactive` (will be activated by script)

---

## Quick Start

### Step 1: Build and Deploy

```bash
# Make script executable
chmod +x deploy-swarm.sh

# Deploy everything
./deploy-swarm.sh
```

**The script will:**
1. Initialize Docker Swarm (if needed)
2. Build Card Authorizer image
3. Create secrets (passwords)
4. Create configs (MySQL init, Logstash)
5. Deploy complete stack
6. Show access information

---

### Step 2: Verify Deployment

```bash
# View services
docker stack services card-authorizer

# View tasks (containers)
docker stack ps card-authorizer

# View logs
docker service logs -f card-authorizer_card-authorizer
```

**Expected services:**
```
NAME                             REPLICAS
card-authorizer_card-authorizer  3/3
card-authorizer_elasticsearch    1/1
card-authorizer_kibana           1/1
card-authorizer_logstash         1/1
card-authorizer_mysql            1/1
card-authorizer_visualizer       1/1
```

---

## Access Services

### Get Your Node IP

```bash
# Linux/Mac
hostname -I | awk '{print $1}'

# Or use Docker
docker node inspect self --format '{{.Status.Addr}}'
```

### Service URLs

| Service | URL | Port |
|---------|-----|------|
| Card Authorizer | http://NODE_IP:8080 | 8080 |
| Kibana | http://NODE_IP:5601 | 5601 |
| Elasticsearch | http://NODE_IP:9200 | 9200 |
| Swarm Visualizer | http://NODE_IP:8081 | 8081 |

Replace `NODE_IP` with your actual node IP.

---

## Test API

### Health Check

```bash
curl http://NODE_IP:8080/actuator/health
```

**Expected response:**
```json
{
  "status": "UP"
}
```

---

### Card Operation

```bash
curl -X POST http://NODE_IP:8080/api/v1/operation \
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

**Expected response:**
```json
{
  "id": 6,
  "message": "SUCCESS"
}
```

---

### Query Card

```bash
curl http://NODE_IP:8080/api/v1/card/4532015112830366
```

---

## View Logs

### Application Logs

```bash
# All 3 replicas
docker service logs -f card-authorizer_card-authorizer

# Last 100 lines
docker service logs --tail 100 card-authorizer_card-authorizer

# Follow logs with timestamp
docker service logs -f --timestamps card-authorizer_card-authorizer
```

---

### Component Logs

```bash
# MySQL logs
docker service logs -f card-authorizer_mysql

# Elasticsearch logs
docker service logs -f card-authorizer_elasticsearch

# Logstash logs
docker service logs -f card-authorizer_logstash

# Kibana logs
docker service logs -f card-authorizer_kibana
```

---

## Kibana - Centralized Logging

### Access Kibana

```bash
open http://NODE_IP:5601
```

### Configure Index Pattern

1. Open Kibana
2. Go to **Management** → **Stack Management**
3. Click **Index Patterns** → **Create index pattern**
4. Enter pattern name: `card-authorizer-logs-*`
5. Select timestamp field: `@timestamp`
6. Click **Create index pattern**

### View Logs

1. Go to **Discover**
2. Select index pattern: `card-authorizer-logs-*`
3. Set time range: **Last 15 minutes**
4. View logs from all 3 replicas!

**Useful filters:**
```
log_level: "ERROR"           # View errors
log_level: "INFO"            # View info logs
application: "card-authorizer"  # Application logs
```

---

## Scaling

### Manual Scaling

```bash
# Scale to 5 replicas
docker service scale card-authorizer_card-authorizer=5

# Scale to 10 replicas
docker service scale card-authorizer_card-authorizer=10

# Scale back to 3 replicas
docker service scale card-authorizer_card-authorizer=3

# Verify
docker service ps card-authorizer_card-authorizer
```

---

### Check Current Scale

```bash
docker service ls | grep card-authorizer
```

---

## Updates and Rollbacks

### Update Application

```bash
# Rebuild image
docker build -t card-authorizer:v2 .

# Update service (rolling update)
docker service update \
  --image card-authorizer:v2 \
  card-authorizer_card-authorizer

# Monitor update progress
docker service ps card-authorizer_card-authorizer
```

**Swarm will:**
- Update one replica at a time
- Wait 10 seconds between updates
- Maintain 3 replicas during update
- Rollback automatically on failure

---

### Manual Rollback

```bash
# Rollback to previous version
docker service rollback card-authorizer_card-authorizer

# Verify rollback
docker service ps card-authorizer_card-authorizer
```

---

## Monitoring

### Swarm Visualizer

Access the visual monitoring dashboard:

```bash
open http://NODE_IP:8081
```

**Features:**
- Real-time cluster visualization
- Service distribution across nodes
- Container status
- Node health

---

### Service Status

```bash
# List all services
docker service ls

# Detailed service info
docker service inspect card-authorizer_card-authorizer

# Service logs
docker service logs card-authorizer_card-authorizer

# Task details
docker service ps card-authorizer_card-authorizer --no-trunc
```

---

### Resource Usage

```bash
# Node statistics
docker node ls

# Detailed node info
docker node inspect self

# Container stats (on specific node)
docker stats
```

---

## High Availability

### Multiple Replicas

The stack deploys **3 replicas** of the Card Authorizer application:

```yaml
deploy:
  replicas: 3
  placement:
    max_replicas_per_node: 1
```

**Benefits:**
- Load distribution across replicas
- Automatic failover if one fails
- Zero-downtime updates
- Better resource utilization

---

### Service Recovery

Swarm automatically restarts failed containers:

```yaml
deploy:
  restart_policy:
    condition: on-failure
    delay: 5s
    max_attempts: 3
```

Test automatic recovery:

```bash
# Get container ID
docker ps | grep card-authorizer

# Kill a container
docker kill <container-id>

# Watch Swarm restart it
docker service ps card-authorizer_card-authorizer
```

---

## Resource Management

### Resource Limits

Each service has defined resource limits:

```yaml
deploy:
  resources:
    limits:
      cpus: '0.5'
      memory: 1G
    reservations:
      cpus: '0.25'
      memory: 512M
```

---

### View Resource Usage

```bash
# Service resource allocation
docker service inspect --format='{{.Spec.TaskTemplate.Resources}}' \
  card-authorizer_card-authorizer

# Live container stats
docker stats --no-stream
```

---

## Networks

### Network Architecture

The stack uses three overlay networks:

1. **frontend** - Public access (card-authorizer, kibana, visualizer)
2. **backend** - Internal only (mysql, application)
3. **elk** - ELK stack communication (elasticsearch, logstash, kibana)

```bash
# List networks
docker network ls | grep card-authorizer

# Inspect network
docker network inspect card-authorizer_frontend
```

---

## Persistence

### Volumes

Data persists across restarts:

- **mysql-data** - Database files
- **elasticsearch-data** - Log indices

```bash
# List volumes
docker volume ls | grep card-authorizer

# Inspect volume
docker volume inspect card-authorizer_mysql-data

# Backup volume
docker run --rm -v card-authorizer_mysql-data:/data \
  -v $(pwd):/backup alpine \
  tar czf /backup/mysql-backup.tar.gz /data
```

---

## Secrets Management

Swarm uses native secrets for sensitive data:

```bash
# List secrets
docker secret ls

# Inspect secret (won't show content)
docker secret inspect mysql_root_password

# Create new secret
echo "new_password" | docker secret create new_secret -

# Remove secret (requires service update)
docker secret rm mysql_root_password
```

---

## Configuration Management

Swarm uses configs for non-sensitive configuration:

```bash
# List configs
docker config ls

# Inspect config
docker config inspect mysql-init

# Create new config
docker config create new_config config_file.txt

# Remove config
docker config rm mysql-init
```

---

## Load Balancing

### Automatic Load Balancing

Swarm provides built-in load balancing:

```bash
# Test load distribution
for i in {1..10}; do
  curl -s http://NODE_IP:8080/actuator/health | grep status
  sleep 1
done

# View which replica handled each request in logs
docker service logs card-authorizer_card-authorizer | grep "health"
```

**Features:**
- Round-robin distribution
- Automatic replica discovery
- No external load balancer needed
- Session affinity (optional)

---

## Multi-Node Deployment

### Add Worker Nodes

On manager node:

```bash
# Get join token
docker swarm join-token worker
```

On worker nodes:

```bash
# Join swarm (use token from above)
docker swarm join --token TOKEN MANAGER_IP:2377
```

---

### Verify Cluster

```bash
# List all nodes
docker node ls

# View node details
docker node inspect <node-name>

# See service distribution
docker service ps card-authorizer_card-authorizer
```

---

### Node Management

```bash
# Drain node (move services away)
docker node update --availability drain <node-name>

# Activate node
docker node update --availability active <node-name>

# Remove node
docker node rm <node-name>
```

---

## Troubleshooting

### Services Not Starting

```bash
# Check service status
docker service ps card-authorizer_card-authorizer --no-trunc

# View service logs
docker service logs card-authorizer_card-authorizer

# Inspect service
docker service inspect card-authorizer_card-authorizer
```

---

### Connection Issues

```bash
# Test network connectivity between services
docker run --rm --network card-authorizer_backend \
  alpine ping -c 3 mysql

docker run --rm --network card-authorizer_elk \
  alpine ping -c 3 elasticsearch
```

---

### Port Conflicts

```bash
# Check ports in use
netstat -tuln | grep -E '8080|3306|9200|5601'

# Change ports in stack file
ports:
  - "8081:8080"  # Instead of 8080:8080
```

---

### Image Issues

```bash
# Rebuild image
docker build --no-cache -t card-authorizer:latest .

# Verify image exists
docker images | grep card-authorizer

# Pull image to all nodes (if using registry)
docker service update --force card-authorizer_card-authorizer
```

---

### Reset Everything

```bash
# Remove stack
docker stack rm card-authorizer

# Leave swarm
docker swarm leave --force

# Reinitialize
docker swarm init

# Redeploy
./deploy-swarm.sh
```

---

## Cleanup

### Using Script

```bash
chmod +x cleanup-swarm.sh
./cleanup-swarm.sh
```

The script will prompt you to:
1. Remove stack (services)
2. Remove secrets
3. Remove configs
4. Remove volumes (optional - deletes data)

---

### Manual Cleanup

```bash
# Remove stack
docker stack rm card-authorizer

# Wait for services to stop
sleep 30

# Remove secrets
docker secret rm mysql_root_password mysql_password

# Remove configs
docker config rm mysql-init logstash-pipeline logstash-config

# Remove volumes (deletes data!)
docker volume rm card-authorizer_mysql-data
docker volume rm card-authorizer_elasticsearch-data

# Leave swarm (optional)
docker swarm leave --force
```

---

## Comparison

### Docker Swarm vs Kubernetes

| Feature | Docker Swarm | Kubernetes |
|---------|--------------|------------|
| Setup Complexity | Very Easy | Complex |
| Learning Curve | Low | High |
| Resource Usage | Light | Heavy |
| Scaling | Easy | Advanced |
| Load Balancing | Built-in | Requires setup |
| Multi-cloud | Limited | Excellent |
| Ecosystem | Smaller | Vast |
| Best For | Small/Medium | Enterprise |

---

### Docker Swarm vs Docker Compose

| Feature | Docker Swarm | Docker Compose |
|---------|--------------|----------------|
| Multi-node | Yes | No |
| High Availability | Yes | No |
| Auto-scaling | Yes | No |
| Rolling Updates | Yes | No |
| Load Balancing | Built-in | No |
| Best For | Production | Development |

---

## Use Cases

### When to Use Docker Swarm

**Best for:**
- Small to medium deployments
- Teams familiar with Docker
- Quick production deployments
- Resource-constrained environments
- Simple orchestration needs
- Internal applications

**Examples:**
- Company internal tools
- Microservices (< 20 services)
- Dev/staging environments
- Small production workloads
- IoT edge deployments

---

### When to Use Kubernetes Instead

**Better for:**
- Large-scale deployments (100+ pods)
- Multi-cloud requirements
- Complex networking needs
- Advanced auto-scaling
- Extensive monitoring/logging
- Regulatory compliance
- Enterprise support needed

---

## Advanced Configuration

### Custom Networks

```bash
# Create encrypted overlay network
docker network create \
  --driver overlay \
  --opt encrypted \
  secure-network

# Attach service to network
docker service update \
  --network-add secure-network \
  card-authorizer_card-authorizer
```

---

### Service Constraints

Place services on specific nodes:

```yaml
deploy:
  placement:
    constraints:
      - node.role == manager
      - node.labels.type == database
```

Label nodes:

```bash
docker node update --label-add type=database node1
```

---

### Update Configurations

```yaml
deploy:
  update_config:
    parallelism: 2       # Update 2 at a time
    delay: 10s           # Wait 10s between
    failure_action: rollback
    order: start-first   # Start new before stopping old
```

---

## File Structure

```
.
├── docker-swarm-stack.yml      # Swarm stack file
├── deploy-swarm.sh             # Deployment script
├── cleanup-swarm.sh            # Cleanup script
├── Dockerfile                  # Application image
├── mysql_init_database.sql     # Database init
├── logstash/
│   ├── logstash.conf          # Pipeline config
│   └── logstash.yml           # Settings
└── README-DOCKER-SWARM.md     # This file
```

---

## Example Workflow

### Initial Deployment

```bash
# 1. Extract files
unzip Card-Authorizer-Docker-Swarm.zip
cd card-authorizer

# 2. Deploy
chmod +x deploy-swarm.sh
./deploy-swarm.sh

# 3. Test
curl http://NODE_IP:8080/actuator/health

# 4. Access Kibana
open http://NODE_IP:5601
```

---

### Daily Operations

```bash
# View status
docker service ls

# View logs
docker service logs -f card-authorizer_card-authorizer

# Scale up
docker service scale card-authorizer_card-authorizer=5

# Update application
docker build -t card-authorizer:v2 .
docker service update --image card-authorizer:v2 \
  card-authorizer_card-authorizer
```

---

### Maintenance

```bash
# Backup database
docker run --rm \
  -v card-authorizer_mysql-data:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/mysql-backup.tar.gz /data

# View cluster health
docker node ls
docker service ls

# Remove old images
docker image prune -a
```

---

## Performance Tuning

### Optimize Resource Limits

```yaml
deploy:
  resources:
    limits:
      cpus: '1.0'      # Increase for better performance
      memory: 2G       # Increase for more concurrent users
```

---

### Optimize MySQL

Add to mysql service environment:

```yaml
environment:
  - MYSQL_INNODB_BUFFER_POOL_SIZE=1G
  - MYSQL_MAX_CONNECTIONS=200
```

---

### Optimize Elasticsearch

```yaml
environment:
  - ES_JAVA_OPTS=-Xms1g -Xmx1g  # Increase heap
```

---

## Security Best Practices

### 1. Use Secrets

Never put passwords in stack file:

```yaml
environment:
  - MYSQL_PASSWORD_FILE=/run/secrets/mysql_password
secrets:
  - mysql_password
```

---

### 2. Use Private Networks

```yaml
networks:
  backend:
    driver: overlay
    internal: true  # No external access
```

---

### 3. Limit Resources

Prevent resource exhaustion:

```yaml
deploy:
  resources:
    limits:
      cpus: '0.5'
      memory: 1G
```

---

### 4. Regular Updates

```bash
# Update base images regularly
docker pull mysql:8.0
docker pull elasticsearch:8.11.0

# Update application
docker build -t card-authorizer:latest .
docker service update --image card-authorizer:latest \
  card-authorizer_card-authorizer
```

---

## Checklist

### Pre-deployment
- [ ] Docker installed
- [ ] Swarm initialized
- [ ] Sufficient resources (8GB RAM, 4 CPU)
- [ ] Ports available (8080, 3306, 9200, 5601)
- [ ] Files extracted

### Deployment
- [ ] deploy-swarm.sh executed
- [ ] All services running (6/6)
- [ ] Health check passing
- [ ] API responding
- [ ] Kibana accessible

### Post-deployment
- [ ] Index pattern configured
- [ ] Logs visible in Kibana
- [ ] Test operations successful
- [ ] Monitoring dashboard accessible

---

## Support

- **Email:** wevertonsc@gmail.com
- **Institution:** TUS - Technology University Shannon - Athlone
- **Course:** Object-Oriented Programming I

---

**Status:** Production-Ready Docker Swarm Deployment

Docker Swarm provides a simpler alternative to Kubernetes while maintaining production-grade features like high availability, load balancing, and zero-downtime updates.

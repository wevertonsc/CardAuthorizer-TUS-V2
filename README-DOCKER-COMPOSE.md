# Card Authorizer - Docker Compose

## Overview

Simpler alternative to Kubernetes for local testing with Docker Compose.

**Complete Stack:**
- Card Authorizer (1 container)
- MySQL
- Elasticsearch
- Logstash
- Kibana

---

## Quick Start

### Step 1: Build and Start

```bash
docker-compose up --build -d
```

**This will:**
1. Build the Card Authorizer image
2. Download MySQL and ELK images
3. Start all containers
4. Configure network and volumes

---

### Step 2: Verify Status

```bash
docker-compose ps
```

**Expected:**
```
NAME                              STATUS
card-authorizer-app               Up
card-authorizer-elasticsearch     Up (healthy)
card-authorizer-kibana            Up (healthy)
card-authorizer-logstash          Up
card-authorizer-mysql             Up (healthy)
```

---

### Step 3: View Logs

```bash
# All containers
docker-compose logs -f

# Application only
docker-compose logs -f card-authorizer

# MySQL only
docker-compose logs -f mysql
```

---

## Access Services

| Service | URL | Port |
|---------|-----|------|
| Card Authorizer | http://localhost:8080 | 8080 |
| Kibana | http://localhost:5601 | 5601 |
| Elasticsearch | http://localhost:9200 | 9200 |
| MySQL | localhost:3306 | 3306 |

---

## Test API

### Health Check:

```bash
curl http://localhost:8080/actuator/health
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

---

### Query Card:

```bash
curl http://localhost:8080/api/v1/card/4532015112830366
```

---

## Kibana

### Access:

```bash
open http://localhost:5601
```

### Configure Index Pattern:

1. Management → Index Patterns → Create
2. Name: `card-authorizer-logs-*`
3. Timestamp field: `@timestamp`
4. Create

### View Logs:

1. Menu → Discover
2. Select index pattern
3. View logs!

---

## Useful Commands

### Stop Everything:

```bash
docker-compose down
```

---

### Stop and Remove Volumes:

```bash
docker-compose down -v
```

**WARNING: This deletes all data!**

---

### Restart a Service:

```bash
docker-compose restart card-authorizer
```

---

### View Resources:

```bash
docker stats
```

---

### Rebuild:

```bash
docker-compose build --no-cache card-authorizer
docker-compose up -d
```

---

## Access MySQL

### Via Docker:

```bash
docker-compose exec mysql mysql -u root -p[password] card_authorizer
```

---

### Via MySQL Client:

```bash
mysql -h 127.0.0.1 -P 3306 -u root -p[password] card_authorizer
```

**Useful queries:**
```sql
-- View cards
SELECT * FROM card;

-- View history
SELECT * FROM history ORDER BY date_operation DESC LIMIT 10;

-- View today's operations
SELECT COUNT(*) FROM history WHERE DATE(date_operation) = CURDATE();
```

---

## File Structure

```
.
├── docker-compose.yml          # Orchestration
├── Dockerfile                  # Application build
├── mysql_init_database.sql     # Initial data
├── logstash/
│   ├── logstash.conf          # Pipeline config
│   └── logstash.yml           # Settings
└── README-DOCKER-COMPOSE.md   # This file
```

---

## Verify Elasticsearch

### Status:

```bash
curl http://localhost:9200/_cluster/health?pretty
```

---

### Indices:

```bash
curl http://localhost:9200/_cat/indices?v
```

---

### Search Logs:

```bash
curl http://localhost:9200/card-authorizer-logs-*/_search?pretty
```

---

## Persistent Volumes

### List Volumes:

```bash
docker volume ls | grep card-authorizer
```

**Created volumes:**
- `mysql-data` - MySQL data
- `elasticsearch-data` - Elasticsearch data

---

### Backup Volume:

```bash
# MySQL
docker run --rm \
  -v $(pwd):/backup \
  -v card-authorizer_mysql-data:/data \
  alpine tar czf /backup/mysql-backup.tar.gz /data

# Elasticsearch
docker run --rm \
  -v $(pwd):/backup \
  -v card-authorizer_elasticsearch-data:/data \
  alpine tar czf /backup/elasticsearch-backup.tar.gz /data
```

---

## Troubleshooting

### Containers won't start:

```bash
# View detailed logs
docker-compose logs

# View events
docker-compose events
```

---

### Elasticsearch OOMKilled:

```bash
# Edit docker-compose.yml
# Reduce heap:
ES_JAVA_OPTS=-Xms256m -Xmx256m

# Restart
docker-compose restart elasticsearch
```

---

### Ports in Use:

```bash
# View ports in use
lsof -i :8080
lsof -i :3306
lsof -i :9200
lsof -i :5601

# Change ports in docker-compose.yml
ports:
  - "8081:8080"  # Instead of 8080:8080
```

---

### Application won't connect to MySQL:

```bash
# Verify MySQL is ready
docker-compose exec mysql mysqladmin ping -p[password]

# View MySQL logs
docker-compose logs mysql

# Test connectivity
docker-compose exec card-authorizer nc -zv mysql 3306
```

---

## Complete Cleanup

### Remove Everything:

```bash
# Stop and remove containers + networks + volumes
docker-compose down -v

# Remove images
docker rmi card-authorizer:latest

# Remove orphan volumes
docker volume prune -f
```

---

## Monitoring

### Real-time Resources:

```bash
docker stats
```

---

### Real-time Logs:

```bash
docker-compose logs -f --tail=100
```

---

### Specific Logs:

```bash
# Last 50 lines from application
docker-compose logs --tail=50 card-authorizer

# Follow error logs
docker-compose logs -f card-authorizer | grep ERROR
```

---

## Update Application

### After code changes:

```bash
# Rebuild
docker-compose build card-authorizer

# Restart
docker-compose up -d card-authorizer
```

---

## Scale Application

### Multiple Instances:

```bash
# 3 application instances
docker-compose up -d --scale card-authorizer=3
```

**Note:** Requires separate load balancer configuration (nginx).

---

## Environment Variables

### Create .env file:

```bash
# .env
MYSQL_ROOT_PASSWORD=[password]
MYSQL_DATABASE=card_authorizer
ES_JAVA_OPTS=-Xms512m -Xmx512m
SPRING_PROFILES_ACTIVE=production
```

### Use in docker-compose.yml:

```yaml
environment:
  - MYSQL_ROOT_PASSWORD=${MYSQL_ROOT_PASSWORD}
```

---

## Performance Tips

### 1. Allocate More Memory:

```yaml
# In each service
deploy:
  resources:
    limits:
      memory: 2G
    reservations:
      memory: 1G
```

---

### 2. Use Named Volumes:

```yaml
volumes:
  mysql-data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /path/to/mysql/data
```

---

## Docker Compose vs Kubernetes

| Feature | Docker Compose | Kubernetes |
|---------|----------------|------------|
| **Simplicity** | Very Easy | Advanced |
| **Production** | Limited | Yes |
| **Scaling** | Limited | Excellent |
| **HA** | No | Yes |
| **Setup** | Minutes | Hours |

**Use Docker Compose for:**
- Local development
- Quick tests
- POC
- Demos

**Use Kubernetes for:**
- Production
- High availability
- Auto-scaling
- Multiple environments

---

## Complete Example

```bash
# 1. Clone and enter directory
cd card-authorizer

# 2. Start everything
docker-compose up -d

# 3. Wait for containers to be ready (~2 minutes)
watch docker-compose ps

# 4. Test API
curl http://localhost:8080/actuator/health

# 5. Access Kibana
open http://localhost:5601

# 6. View logs
docker-compose logs -f card-authorizer

# 7. Cleanup
docker-compose down -v
```

---

## Checklist

- [ ] Docker and Docker Compose installed
- [ ] Required files present
- [ ] Ports 8080, 3306, 9200, 5601 free
- [ ] `docker-compose up -d` executed
- [ ] All containers running (healthy)
- [ ] API responding
- [ ] Kibana accessible
- [ ] Logs appearing in Kibana

---

**Status:** Docker Compose Ready for Local Use

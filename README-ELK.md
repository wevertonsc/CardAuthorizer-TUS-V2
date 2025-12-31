# Complete Guide - ELK Stack on Kubernetes

## Overview

This guide details how to configure, test, and use the ELK stack (Elasticsearch, Logstash, Kibana) to centralize logs from the Card Authorizer application.

---

## ELK Architecture

```
Card Authorizer (3 Pods) → Logstash (Parser) → Elasticsearch (Storage) → Kibana (Visualization)
```

---

## Deploy ELK Stack

### 1. Complete Deploy:

```bash
# Deploy everything including ELK
./deploy-k8s.sh
```

---

### 2. Deploy Only ELK:

```bash
# Elasticsearch
kubectl apply -f k8s/04-elasticsearch.yaml
kubectl wait --for=condition=ready pod -l app=elasticsearch -n card-authorizer --timeout=300s

# Logstash
kubectl apply -f k8s/05-logstash.yaml

# Kibana
kubectl apply -f k8s/06-kibana.yaml
kubectl wait --for=condition=ready pod -l app=kibana -n card-authorizer --timeout=300s
```

---

## Verify Status

### Running Pods:

```bash
kubectl get pods -n card-authorizer | grep -E "elasticsearch|logstash|kibana"
```

**Expected:**
```
elasticsearch-xxxxx-xxxxx   1/1     Running   0          5m
logstash-xxxxx-xxxxx        1/1     Running   0          4m
kibana-xxxxx-xxxxx          1/1     Running   0          3m
```

---

### Services:

```bash
kubectl get svc -n card-authorizer | grep -E "elasticsearch|logstash|kibana"
```

---

## Access Kibana

### Option 1: NodePort (Minikube)

```bash
# Get Minikube IP
minikube ip
# Example: 192.168.49.2

# Access in browser
open http://192.168.49.2:30561
```

---

### Option 2: Port-Forward

```bash
kubectl port-forward svc/kibana-service 5601:5601 -n card-authorizer

# Access in browser
open http://localhost:5601
```

---

### Option 3: Minikube Service

```bash
minikube service kibana-service -n card-authorizer
```

---

## Configure Kibana

### Step 1: First Time in Kibana

1. Access Kibana (http://localhost:5601)
2. Click on **"Explore on my own"**

---

### Step 2: Create Index Pattern

1. **Menu** → **Management** → **Stack Management**
2. **Kibana** → **Index Patterns**
3. **Create index pattern**

**Configuration:**
```
Index pattern name: card-authorizer-logs-*
Timestamp field: @timestamp
```

4. Click **Create index pattern**

---

### Step 3: View Logs

1. **Menu** → **Discover**
2. Select index pattern: `card-authorizer-logs-*`
3. Adjust time range (top right) to **"Last 15 minutes"**

**You will see the application logs!**

---

## Useful Queries in Kibana

### View Only Errors:

```
log_level: "ERROR"
```

---

### View Operation Logs:

```
log_message: "Operation completed"
```

---

### View Specific Card:

```
log_message: "4532015112830366"
```

---

### View by Log Level:

```
log_level: "INFO" OR log_level: "WARN" OR log_level: "ERROR"
```

---

## Create Visualizations

### 1. Logs by Level Chart

1. **Menu** → **Visualize** → **Create visualization**
2. Select **Vertical bar chart**
3. Select index: `card-authorizer-logs-*`

**Configuration:**
- **Y-axis (Metrics):** Count
- **X-axis (Buckets):** Terms
  - Field: `log_level.keyword`
  - Size: 5

4. Click **Update** → **Save**

---

### 2. Logs Timeline

1. **Create visualization** → **Line chart**
2. **Y-axis:** Count
3. **X-axis:** Date Histogram
   - Field: `@timestamp`
   - Interval: Auto

4. **Save**

---

## Create Dashboard

### 1. Create Dashboard:

1. **Menu** → **Dashboard** → **Create dashboard**
2. **Add** → Select created visualizations
3. Arrange visualizations
4. **Save dashboard**

---

### 2. Suggested Dashboard:

| Visualization | Type | Description |
|--------------|------|-------------|
| Logs Over Time | Line | Logs timeline |
| Log Levels | Pie Chart | Distribution by level |
| Recent Errors | Table | Last 10 errors |
| Requests/min | Gauge | Request rate |

---

## Test Integration

### 1. Generate Test Logs:

```bash
# Make requests to API
for i in {1..10}; do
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
      "value": '$(($RANDOM % 1000 + 100))'.00
    }'
  sleep 2
done
```

---

### 2. Generate Error Logs:

```bash
# Invalid CVV (generates ERROR)
curl -X POST http://localhost:8080/api/v1/operation \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "999",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'

# Card not found (generates ERROR)
curl -X POST http://localhost:8080/api/v1/operation \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test",
    "number": "4111111111111111",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "test@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

---

### 3. Verify in Kibana:

1. Go to **Discover**
2. Refresh (F5 or Refresh button)
3. You will see the new logs!

**Filter errors:**
```
log_level: "ERROR"
```

---

## Logstash Configuration

### View Current Configuration:

```bash
kubectl get configmap logstash-config -n card-authorizer -o yaml
```

---

### Pipeline Structure:

```
INPUT → FILTER → OUTPUT
```

---

### Input (Receives Logs):

```
input {
  tcp {
    port => 5000
    codec => json_lines
  }
  http {
    port => 8080
  }
}
```

---

### Filter (Processes Logs):

```
filter {
  grok {
    match => { "message" => "%{TIMESTAMP_ISO8601:timestamp} - %{GREEDYDATA:log_message}" }
  }
  
  mutate {
    add_field => { "application" => "card-authorizer" }
  }
  
  # Detect log level
  if [log_message] =~ /ERROR/ {
    mutate { add_field => { "log_level" => "ERROR" } }
  }
}
```

---

### Output (Send to Elasticsearch):

```
output {
  elasticsearch {
    hosts => ["elasticsearch-service:9200"]
    index => "card-authorizer-logs-%{+YYYY.MM.dd}"
  }
}
```

---

## Verify Elasticsearch

### Via Port-Forward:

```bash
# Port-forward Elasticsearch
kubectl port-forward svc/elasticsearch-service 9200:9200 -n card-authorizer

# Verify health
curl http://localhost:9200/_cluster/health?pretty

# List indices
curl http://localhost:9200/_cat/indices?v

# View today's logs
curl http://localhost:9200/card-authorizer-logs-$(date +%Y.%m.%d)/_search?pretty
```

---

### Created Indices:

```bash
curl http://localhost:9200/_cat/indices?v | grep card-authorizer
```

**Expected:**
```
green open card-authorizer-logs-2025.12.29 ...
green open card-authorizer-logs-2025.12.28 ...
```

A new index is created per day!

---

## Metrics and Statistics

### Total Documents:

```bash
curl http://localhost:9200/card-authorizer-logs-*/_count?pretty
```

---

### Logs by Level:

```bash
curl -X GET "localhost:9200/card-authorizer-logs-*/_search?pretty" -H 'Content-Type: application/json' -d'
{
  "size": 0,
  "aggs": {
    "log_levels": {
      "terms": {
        "field": "log_level.keyword"
      }
    }
  }
}
'
```

---

## Troubleshooting

### Logs not appearing in Kibana:

**1. Check Logstash:**
```bash
kubectl logs -f -l app=logstash -n card-authorizer
```

**2. Check Elasticsearch:**
```bash
kubectl logs -f -l app=elasticsearch -n card-authorizer
```

**3. Test connectivity:**
```bash
# From inside a pod
kubectl exec -it <card-authorizer-pod> -n card-authorizer -- \
  nc -zv elasticsearch-service 9200
```

---

### Kibana won't start:

```bash
# View logs
kubectl logs -f -l app=kibana -n card-authorizer

# Verify Elasticsearch is ready
kubectl get pods -l app=elasticsearch -n card-authorizer
```

---

### Elasticsearch with OOMKilled:

```bash
# Increase Minikube memory
minikube delete
minikube start --memory=8192 --cpus=4

# Or reduce Elasticsearch heap
# Edit: k8s/04-elasticsearch.yaml
# ES_JAVA_OPTS: "-Xms256m -Xmx256m"
```

---

## Kibana Best Practices

### 1. Always use Time Range

- **Last 15 minutes** - For debugging
- **Last 24 hours** - For daily analysis
- **Last 7 days** - For trends

---

### 2. Save Frequent Searches

1. Make a useful query
2. Click **Save** (top right)
3. Give a name (ex: "Recent Errors")
4. Use later in **Saved Searches**

---

### 3. Use Filters

Instead of complex queries, use filters:
1. Click **+ Add filter**
2. Field: `log_level.keyword`
3. Operator: `is`
4. Value: `ERROR`

---

## Log Rotation

Elasticsearch creates a new index per day:
- `card-authorizer-logs-2025.12.29`
- `card-authorizer-logs-2025.12.30`
- etc.

**Remove old indices:**
```bash
# Delete indices older than 30 days
curl -X DELETE "localhost:9200/card-authorizer-logs-2025.11.*"
```

**Or configure ILM (Index Lifecycle Management) in Elasticsearch.**

---

## ELK Checklist

- Elasticsearch running and healthy
- Logstash receiving logs
- Kibana accessible
- Index pattern created
- Logs appearing in Discover
- Visualizations created
- Dashboard configured
- Load tests working

---

## Additional Resources

- **Elasticsearch Docs:** https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html
- **Logstash Docs:** https://www.elastic.co/guide/en/logstash/current/index.html
- **Kibana Docs:** https://www.elastic.co/guide/en/kibana/current/index.html

---

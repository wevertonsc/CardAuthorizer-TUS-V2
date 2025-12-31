# Card Authorizer Helm Chart

A complete Helm chart for deploying the Card Authorizer application with MySQL, Elasticsearch, Logstash, and Kibana (ELK Stack).

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- Docker image `card-authorizer:latest` built and available

## Components

- **Card Authorizer**: Spring Boot application (3 replicas by default)
- **MySQL 8.0**: Database for card and client data
- **Elasticsearch 8.11**: Log storage and search
- **Logstash 8.11**: Log processing and forwarding
- **Kibana 8.11**: Log visualization dashboard

## Quick Start

### 1. Build Docker Image

```bash
docker build -t card-authorizer:latest .
```

### 2. Install Chart (Production)

```bash
helm install card-authorizer ./card-authorizer-chart
```

### 3. Access Application

- **API**: http://localhost:30080
- **Kibana**: http://localhost:30561

## Installation Options

### Development Environment

```bash
helm install card-authorizer-dev ./card-authorizer-chart -f card-authorizer-chart/values-dev.yaml
```

**Features**:
- 1 replica
- Reduced resources
- No persistence
- Development profile

### Production Environment

```bash
helm install card-authorizer-prod ./card-authorizer-chart -f card-authorizer-chart/values-prod.yaml
```

**Features**:
- 5 replicas
- Autoscaling (3-15 pods)
- Persistent storage
- Production profile
- Higher resource limits

### Custom Installation

```bash
# Set specific values
helm install card-authorizer ./card-authorizer-chart \
  --set cardAuthorizer.replicaCount=3 \
  --set mysql.auth.rootPassword=mysecretpassword \
  --set global.environment=staging

# Use multiple value files
helm install card-authorizer ./card-authorizer-chart \
  -f card-authorizer-chart/values.yaml \
  -f card-authorizer-chart/values-prod.yaml \
  -f my-custom-values.yaml
```

## Configuration

### Key Configuration Options

| Parameter | Description | Default |
|-----------|-------------|---------|
| `cardAuthorizer.replicaCount` | Number of application replicas | `3` |
| `cardAuthorizer.image.tag` | Image tag | `latest` |
| `cardAuthorizer.service.nodePort` | NodePort for external access | `30080` |
| `cardAuthorizer.autoscaling.enabled` | Enable HPA | `true` |
| `mysql.auth.rootPassword` | MySQL root password | `rootpassword` |
| `mysql.persistence.enabled` | Enable MySQL persistence | `true` |
| `mysql.persistence.size` | PVC size | `5Gi` |
| `kibana.service.nodePort` | Kibana NodePort | `30561` |

### Complete Configuration

See [values.yaml](values.yaml) for all available options.

## Management Commands

### View Status

```bash
# List all releases
helm list

# Get release status
helm status card-authorizer

# View pods
kubectl get pods -n card-authorizer

# View services
kubectl get svc -n card-authorizer
```

### Upgrade

```bash
# Upgrade with new values
helm upgrade card-authorizer ./card-authorizer-chart

# Upgrade with custom values
helm upgrade card-authorizer ./card-authorizer-chart -f values-prod.yaml

# Upgrade specific parameter
helm upgrade card-authorizer ./card-authorizer-chart \
  --set cardAuthorizer.image.tag=v2.0.0
```

### Rollback

```bash
# View release history
helm history card-authorizer

# Rollback to previous version
helm rollback card-authorizer

# Rollback to specific revision
helm rollback card-authorizer 1
```

### Uninstall

```bash
# Uninstall release
helm uninstall card-authorizer

# Uninstall and delete namespace
helm uninstall card-authorizer
kubectl delete namespace card-authorizer
```

## Troubleshooting

### View Logs

```bash
# Application logs
kubectl logs -f -l app=card-authorizer -n card-authorizer

# MySQL logs
kubectl logs -f -l app=mysql -n card-authorizer

# All pods
kubectl logs -f --all-containers=true -n card-authorizer
```

### Debug Pods

```bash
# Describe pod
kubectl describe pod <pod-name> -n card-authorizer

# Get events
kubectl get events -n card-authorizer --sort-by='.lastTimestamp'

# Execute shell in pod
kubectl exec -it <pod-name> -n card-authorizer -- /bin/sh
```

### Common Issues

**Pods not starting**:
```bash
kubectl describe pod -l app=card-authorizer -n card-authorizer
kubectl logs -l app=card-authorizer -n card-authorizer
```

**Image pull errors**:
```bash
# Verify image exists
docker images | grep card-authorizer

# Rebuild image
docker build -t card-authorizer:latest .
```

**Database connection issues**:
```bash
# Check MySQL status
kubectl get pod -l app=mysql -n card-authorizer
kubectl logs -l app=mysql -n card-authorizer
```

## Testing

### Test API Endpoints

```bash
# Health check
curl http://localhost:30080/actuator/health

# Get card by number
curl http://localhost:30080/api/v1/card/6011111111111117

# Test from inside cluster
kubectl run -it --rm debug --image=busybox --restart=Never -n card-authorizer -- \
  wget -qO- http://card-authorizer-service:8080/actuator/health
```

### Load Testing

```bash
# Scale up
kubectl scale deployment card-authorizer -n card-authorizer --replicas=10

# Watch autoscaling
kubectl get hpa card-authorizer-hpa -n card-authorizer -w
```

## Customization

### Custom Values File

Create `my-values.yaml`:

```yaml
cardAuthorizer:
  replicaCount: 5
  image:
    tag: v2.0.0
  
  resources:
    limits:
      memory: 2Gi

mysql:
  auth:
    rootPassword: my-super-secret-password
  
  persistence:
    size: 20Gi
```

Install with:
```bash
helm install card-authorizer ./card-authorizer-chart -f my-values.yaml
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Kubernetes                          │
│                                                             │
│  ┌──────────────────┐      ┌─────────────────────────┐    │
│  │  Card Authorizer │◄─────┤  MySQL (Persistent)     │    │
│  │   (3 replicas)   │      └─────────────────────────┘    │
│  │   Port: 30080    │                                       │
│  └─────────┬────────┘                                       │
│            │                                                 │
│            ▼                                                 │
│  ┌─────────────────────────────────────────────────┐       │
│  │              ELK Stack                           │       │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────────┐  │       │
│  │  │Logstash  │→ │Elastic   │→ │Kibana        │  │       │
│  │  │          │  │search    │  │Port: 30561   │  │       │
│  │  └──────────┘  └──────────┘  └──────────────┘  │       │
│  └─────────────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

## Contributing

1. Fork the repository
2. Create your feature branch
3. Make changes to chart
4. Test with `helm lint`
5. Submit pull request

## License

MIT

## Support

For issues and questions:
- GitHub Issues: https://github.com/yourusername/card-authorizer/issues
- Email: weverton@example.com

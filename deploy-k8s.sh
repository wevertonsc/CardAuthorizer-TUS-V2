#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
#| TUS - Technology University Shannon - Athlone            |
#| Container Design and Deployment - (AL_KCNCM_9_1) 29433	  |
#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +
#| Candidate: Weverton de Souza Castanho		                |
#| Email: wevertonsc@gmail.com				                      |
#| Data: 31.DECEMBER.2025					                          |
#+- - - - - - - - - - - - - - - - - - - - - - - - - - - - - +

#!/bin/bash

# ===================================
# Card Authorizer - Kubernetes Deploy Script
# ===================================

set -e

echo "======================================"
echo "Card Authorizer - Kubernetes Deployment"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[OK]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

print_status "kubectl is installed"

# Check if Docker image exists
if ! docker images | grep -q "card-authorizer"; then
    print_warning "Docker image 'card-authorizer:latest' not found."
    echo "Building Docker image..."
    docker build -t card-authorizer:latest .
    print_status "Docker image built successfully"
fi

# Apply Kubernetes manifests
echo ""
echo "======================================"
echo "Deploying to Kubernetes..."
echo "======================================"
echo ""

print_status "Creating namespace..."
kubectl apply -f k8s/00-namespace.yaml

print_status "Creating ConfigMaps..."
kubectl apply -f k8s/01-configmap.yaml
kubectl apply -f k8s/03-mysql-init-configmap.yaml
kubectl apply -f k8s/05-logstash.yaml

print_status "Creating Secrets..."
kubectl apply -f k8s/02-secrets.yaml

print_status "Deploying MySQL..."
kubectl apply -f k8s/03-mysql.yaml

print_status "Waiting for MySQL to be ready..."
kubectl wait --for=condition=ready pod -l app=mysql -n card-authorizer --timeout=300s

print_status "Deploying Elasticsearch..."
kubectl apply -f k8s/04-elasticsearch.yaml

print_status "Waiting for Elasticsearch to be ready..."
kubectl wait --for=condition=ready pod -l app=elasticsearch -n card-authorizer --timeout=300s

print_status "Deploying Logstash..."
# Logstash config already applied above
kubectl apply -f k8s/05-logstash.yaml

print_status "Deploying Kibana..."
kubectl apply -f k8s/06-kibana.yaml

print_status "Deploying Card Authorizer (3 replicas)..."
kubectl apply -f k8s/07-card-authorizer.yaml

print_status "Waiting for Card Authorizer pods to be ready..."
kubectl wait --for=condition=ready pod -l app=card-authorizer -n card-authorizer --timeout=300s

echo ""
echo "======================================"
echo "Deployment Complete!"
echo "======================================"
echo ""

# Display deployment status
echo "Pod Status:"
kubectl get pods -n card-authorizer

echo ""
echo "Services:"
kubectl get services -n card-authorizer

echo ""
echo "======================================"
echo "Access Information:"
echo "======================================"
echo ""
echo "Card Authorizer API:"
echo "  - NodePort: http://localhost:30080"
echo "  - Internal: http://card-authorizer-service:8080"
echo ""
echo "Kibana Dashboard:"
echo "  - NodePort: http://localhost:30561"
echo "  - Internal: http://kibana-service:5601"
echo ""
echo "MySQL:"
echo "  - Internal: mysql-service:3306"
echo "  - Database: card_authorizer"
echo ""
echo "Elasticsearch:"
echo "  - Internal: http://elasticsearch-service:9200"
echo ""
echo "======================================"
echo ""
print_status "Deployment completed successfully!"
echo ""
echo "To view logs:"
echo "  kubectl logs -f -l app=card-authorizer -n card-authorizer"
echo ""
echo "To access a pod:"
echo "  kubectl exec -it <pod-name> -n card-authorizer -- /bin/sh"
echo ""

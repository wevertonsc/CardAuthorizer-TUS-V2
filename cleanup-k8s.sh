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
# Card Authorizer - Kubernetes Cleanup Script
# ===================================

set -e

echo "======================================"
echo "Card Authorizer - Kubernetes Cleanup"
echo "======================================"
echo ""

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${YELLOW}WARNING: This will delete all resources in the 'card-authorizer' namespace!${NC}"
echo ""
read -p "Are you sure you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""
echo "Deleting all resources..."
echo ""

# Delete in reverse order
echo -e "${GREEN}[1/8]${NC} Deleting Card Authorizer..."
kubectl delete -f k8s/07-card-authorizer.yaml --ignore-not-found=true

echo -e "${GREEN}[2/8]${NC} Deleting Kibana..."
kubectl delete -f k8s/06-kibana.yaml --ignore-not-found=true

echo -e "${GREEN}[3/8]${NC} Deleting Logstash..."
kubectl delete -f k8s/05-logstash.yaml --ignore-not-found=true

echo -e "${GREEN}[4/8]${NC} Deleting Elasticsearch..."
kubectl delete -f k8s/04-elasticsearch.yaml --ignore-not-found=true

echo -e "${GREEN}[5/8]${NC} Deleting MySQL..."
kubectl delete -f k8s/03-mysql.yaml --ignore-not-found=true

echo -e "${GREEN}[6/8]${NC} Deleting ConfigMaps..."
kubectl delete -f k8s/03-mysql-init-configmap.yaml --ignore-not-found=true
kubectl delete -f k8s/01-configmap.yaml --ignore-not-found=true

echo -e "${GREEN}[7/8]${NC} Deleting Secrets..."
kubectl delete -f k8s/02-secrets.yaml --ignore-not-found=true

echo -e "${GREEN}[8/8]${NC} Deleting Namespace..."
kubectl delete -f k8s/00-namespace.yaml --ignore-not-found=true

echo ""
echo "======================================"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo "======================================"
echo ""
echo "All resources have been deleted from the cluster."
echo ""

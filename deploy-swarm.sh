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
# Card Authorizer - Docker Swarm Deploy Script
# ===================================

set -e

echo "======================================"
echo "Card Authorizer - Docker Swarm Deployment"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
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

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

print_status "Docker is installed"

# Check if running as manager or init swarm
if ! docker node ls &> /dev/null; then
    print_warning "Docker Swarm not initialized. Initializing now..."
    docker swarm init
    print_status "Docker Swarm initialized"
else
    print_status "Docker Swarm already initialized"
fi

# Build Card Authorizer image if not exists
print_info "Checking Card Authorizer image..."
if ! docker images | grep -q "card-authorizer"; then
    print_warning "Card Authorizer image not found. Building now..."
    docker build -t card-authorizer:latest .
    print_status "Card Authorizer image built"
else
    print_status "Card Authorizer image found"
    read -p "Rebuild image? (y/n): " rebuild
    if [ "$rebuild" = "y" ]; then
        docker build -t card-authorizer:latest .
        print_status "Card Authorizer image rebuilt"
    fi
fi

echo ""
echo "======================================"
echo "Creating Secrets and Configs..."
echo "======================================"
echo ""

# Create secrets
print_info "Creating secrets..."

# MySQL root password
if docker secret ls | grep -q "mysql_root_password"; then
    print_warning "Secret 'mysql_root_password' already exists, skipping..."
else
    echo "[password]" | docker secret create mysql_root_password -
    print_status "Secret 'mysql_root_password' created"
fi

# MySQL password
if docker secret ls | grep -q "mysql_password"; then
    print_warning "Secret 'mysql_password' already exists, skipping..."
else
    echo "[password]" | docker secret create mysql_password -
    print_status "Secret 'mysql_password' created"
fi

# Create configs
print_info "Creating configs..."

# MySQL init script
if docker config ls | grep -q "mysql-init"; then
    print_warning "Config 'mysql-init' already exists, skipping..."
else
    if [ -f "mysql_init_database.sql" ]; then
        docker config create mysql-init mysql_init_database.sql
        print_status "Config 'mysql-init' created"
    else
        print_error "File 'mysql_init_database.sql' not found!"
        exit 1
    fi
fi

# Logstash pipeline config
if docker config ls | grep -q "logstash-pipeline"; then
    print_warning "Config 'logstash-pipeline' already exists, skipping..."
else
    if [ -f "logstash/logstash.conf" ]; then
        docker config create logstash-pipeline logstash/logstash.conf
        print_status "Config 'logstash-pipeline' created"
    else
        print_error "File 'logstash/logstash.conf' not found!"
        exit 1
    fi
fi

# Logstash yml config
if docker config ls | grep -q "logstash-config"; then
    print_warning "Config 'logstash-config' already exists, skipping..."
else
    if [ -f "logstash/logstash.yml" ]; then
        docker config create logstash-config logstash/logstash.yml
        print_status "Config 'logstash-config' created"
    else
        print_error "File 'logstash/logstash.yml' not found!"
        exit 1
    fi
fi

echo ""
echo "======================================"
echo "Deploying Stack..."
echo "======================================"
echo ""

# Deploy stack
docker stack deploy -c docker-swarm-stack.yml card-authorizer
print_status "Stack deployed successfully"

echo ""
print_info "Waiting for services to start (30 seconds)..."
sleep 30

echo ""
echo "======================================"
echo "Stack Status"
echo "======================================"
echo ""

# Show services
echo "Services:"
docker stack services card-authorizer

echo ""
echo "Tasks:"
docker stack ps card-authorizer --no-trunc

echo ""
echo "======================================"
echo "Deployment Complete!"
echo "======================================"
echo ""

# Get node IP
NODE_IP=$(docker node inspect self --format '{{.Status.Addr}}')

echo "Access Information:"
echo ""
echo "  Card Authorizer API:"
echo "    - http://$NODE_IP:8080"
echo "    - Health: http://$NODE_IP:8080/actuator/health"
echo ""
echo "  Kibana Dashboard:"
echo "    - http://$NODE_IP:5601"
echo ""
echo "  Elasticsearch:"
echo "    - http://$NODE_IP:9200"
echo ""
echo "  Swarm Visualizer:"
echo "    - http://$NODE_IP:8081"
echo ""
echo "======================================"
echo ""

print_status "Deployment completed successfully!"
echo ""
echo "Useful commands:"
echo "  - View services: docker stack services card-authorizer"
echo "  - View tasks: docker stack ps card-authorizer"
echo "  - View logs: docker service logs -f card-authorizer_card-authorizer"
echo "  - Scale app: docker service scale card-authorizer_card-authorizer=5"
echo "  - Remove stack: docker stack rm card-authorizer"
echo ""

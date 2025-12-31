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
# Card Authorizer - Docker Swarm Cleanup Script
# ===================================

set -e

echo "======================================"
echo "Card Authorizer - Docker Swarm Cleanup"
echo "======================================"
echo ""

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${YELLOW}WARNING: This will remove the complete stack!${NC}"
echo ""
echo "This will remove:"
echo "  - All services (card-authorizer, mysql, elasticsearch, logstash, kibana)"
echo "  - Networks"
echo ""
echo -e "${RED}NOTE: Volumes (data) will be preserved unless you choose to remove them.${NC}"
echo ""

read -p "Are you sure you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""
echo "Removing stack..."
echo ""

# Remove stack
if docker stack ls | grep -q "card-authorizer"; then
    docker stack rm card-authorizer
    echo -e "${GREEN}[OK]${NC} Stack removed"
    
    # Wait for services to be removed
    echo ""
    echo "Waiting for services to be completely removed (30 seconds)..."
    sleep 30
else
    echo -e "${YELLOW}[WARN]${NC} Stack 'card-authorizer' not found"
fi

echo ""
read -p "Remove secrets? (yes/no): " remove_secrets

if [ "$remove_secrets" = "yes" ]; then
    echo ""
    echo "Removing secrets..."
    
    docker secret rm mysql_root_password 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed secret: mysql_root_password" || echo -e "${YELLOW}[WARN]${NC} Secret 'mysql_root_password' not found"
    docker secret rm mysql_password 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed secret: mysql_password" || echo -e "${YELLOW}[WARN]${NC} Secret 'mysql_password' not found"
fi

echo ""
read -p "Remove configs? (yes/no): " remove_configs

if [ "$remove_configs" = "yes" ]; then
    echo ""
    echo "Removing configs..."
    
    docker config rm mysql-init 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed config: mysql-init" || echo -e "${YELLOW}[WARN]${NC} Config 'mysql-init' not found"
    docker config rm logstash-pipeline 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed config: logstash-pipeline" || echo -e "${YELLOW}[WARN]${NC} Config 'logstash-pipeline' not found"
    docker config rm logstash-config 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed config: logstash-config" || echo -e "${YELLOW}[WARN]${NC} Config 'logstash-config' not found"
fi

echo ""
read -p "Remove volumes (THIS WILL DELETE ALL DATA)? (yes/no): " remove_volumes

if [ "$remove_volumes" = "yes" ]; then
    echo ""
    echo -e "${RED}WARNING: Removing volumes will delete all database and Elasticsearch data!${NC}"
    read -p "Are you absolutely sure? Type 'DELETE' to confirm: " final_confirm
    
    if [ "$final_confirm" = "DELETE" ]; then
        echo ""
        echo "Removing volumes..."
        
        docker volume rm card-authorizer_mysql-data 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed volume: mysql-data" || echo -e "${YELLOW}[WARN]${NC} Volume 'mysql-data' not found"
        docker volume rm card-authorizer_elasticsearch-data 2>/dev/null && echo -e "${GREEN}[OK]${NC} Removed volume: elasticsearch-data" || echo -e "${YELLOW}[WARN]${NC} Volume 'elasticsearch-data' not found"
    else
        echo "Volume removal cancelled. Data preserved."
    fi
else
    echo "Volumes preserved. Data is safe."
fi

echo ""
echo "======================================"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo "======================================"
echo ""

# Show remaining resources
echo "Remaining resources:"
echo ""
echo "Stacks:"
docker stack ls 2>/dev/null || echo "  None"
echo ""
echo "Secrets:"
docker secret ls | grep -E "mysql|card" || echo "  None"
echo ""
echo "Configs:"
docker config ls | grep -E "mysql|logstash" || echo "  None"
echo ""
echo "Volumes:"
docker volume ls | grep card-authorizer || echo "  None"
echo ""

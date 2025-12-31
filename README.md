# Card Authorizer - Container Deployment Project

## Project Overview

This project demonstrates a complete container-based deployment solution for a **Card Authorizer** application, developed as part of the MSc. Software Design with Cloud Native Computing program, specifically for the **Container Design and Deployment** module (AL_KCNCM_9_1). The application is a Java Spring Boot service that processes credit card transactions with validation, persistence, and monitoring capabilities.

![00_architecture_diagram.png](./uml/00_architecture_diagram.png)

## Key Features

- **Java Spring Boot Application** with 104 passing tests
- **MySQL 8.0** database for persistent storage
- **Multi-stage Dockerfile** for optimized container builds
- **Four Deployment Options** ranging from local development to production
- **ELK Stack Integration** for centralized logging and monitoring
- **High Availability** with multi-replica deployments
- **Automated Health Checks** and monitoring endpoints

## Deployment Options

The project supports four distinct deployment strategies:

### 1. Local MySQL Deployment
- **Purpose:** Simple development and debugging
- **Complexity:** Very Easy
- **Time:** 2 minutes
- **Components:** Java application + Local MySQL

### 2. Docker Compose Deployment
- **Purpose:** Complete local testing with full stack
- **Complexity:** Easy
- **Time:** 10 minutes
- **Components:** App + MySQL + Elasticsearch + Logstash + Kibana

### 3. Docker Swarm Deployment
- **Purpose:** Production-ready deployment with simpler orchestration
- **Complexity:** Moderate
- **Time:** 20 minutes
- **Components:** 3 app replicas + MySQL + ELK + Swarm Visualizer

### 4. Kubernetes Deployment
- **Purpose:** Enterprise-grade production deployment
- **Complexity:** Advanced
- **Time:** 30 minutes
- **Components:** 3 app pods + MySQL + ELK + Auto-scaling (HPA)

## Technical Stack

- **Application:** Java 17, Spring Boot 3.2.0, Maven
- **Database:** MySQL 8.0 with persistent storage
- **Containerization:** Docker, Multi-stage builds
- **Orchestration:** Docker Compose, Docker Swarm, Kubernetes
- **Monitoring:** ELK Stack (Elasticsearch, Logstash, Kibana)
- **API:** RESTful endpoints with JSON payloads

## Project Structure

```
card-authorizer/
├── src/                    # Java source code
├── Dockerfile              # Multi-stage container build
├── docker-compose.yml      # Local development stack
├── k8s/                    # Kubernetes manifests
│   ├── 00-namespace.yaml
│   ├── 01-configmap.yaml
│   ├── 02-secrets.yaml
│   ├── 03-mysql.yaml
│   ├── 04-elasticsearch.yaml
│   ├── 05-logstash.yaml
│   ├── 06-kibana.yaml
│   ├── 07-card-authorizer.yaml
│   └── 08-ingress.yaml
├── logstash/              # Logstash configuration
├── deploy.sh              # Kubernetes deployment script
├── cleanup.sh             # Kubernetes cleanup script
└── Documentation/         # Comprehensive guides
    ├── README-MASTER.md
    ├── README-MYSQL.md
    ├── README-DOCKER-COMPOSE.md
    ├── README-DOCKER-SWARM.md
    ├── README-DOCKER-K8S.md
    ├── README-ELK.md
    ├── COMPARISON-GUIDE.md
    ├── README.md    
    └── DEPLOYMENT-GUIDE.md
```

## Getting Started

### Prerequisites
- Java 17 or higher
- Maven 3.6+
- Docker 20.10+
- Docker Compose 1.27+
- kubectl (for Kubernetes option)
- Minikube or Kubernetes cluster (for Kubernetes option)

### Quick Start (Local MySQL)
```bash
# Initialize database
mysql -u root -p < mysql_init_database.sql

# Run application
mvn spring-boot:run

# Test health endpoint
curl http://localhost:8080/actuator/health
```

### Quick Start (Docker Compose)
```bash
# Start complete stack
docker-compose up -d

# Access services
# API: http://localhost:8080
# Kibana: http://localhost:5601
```

## API Endpoints

- `POST /api/v1/operation` - Process card operation
- `GET /api/v1/card/{number}` - Query card details
- `GET /actuator/health` - Application health check
- `GET /actuator/metrics` - Application metrics

## Sample Test Cards

- Visa: `4532015112830366` (CVV: 123, Balance: $5,000)
- Mastercard: `5425233430109903` (CVV: 654, Balance: $3,000)
- Amex: `378282246310005` (CVV: 1234, Balance: $20,000)
- Discover: `6011111111111117` (CVV: 222, Balance: $4,500)

## Learning Objectives

This project demonstrates:
1. Containerization of Java applications using Docker
2. Multi-stage Docker builds for optimization
3. Container orchestration with Docker Compose, Docker Swarm, and Kubernetes
4. Persistent storage configuration for stateful applications
5. Centralized logging and monitoring implementation
6. High availability and auto-scaling configurations
7. Infrastructure as Code practices
8. Production deployment strategies

## Assessment Context

This project was developed for **Assignment 2** of the Container Design and Deployment module, demonstrating practical implementation of container technologies in a cloud-native context. The solution showcases different deployment strategies suitable for various environments from development to production.

## Author Information

- **Student:** Weverton da Silva Costa
- **Email:** wevertonsc@gmail.com
- **Institution:** TUS - Technology University Shannon - Athlone
- **Program:** MSc. Software Design with Cloud Native Computing
- **Module:** Container Design and Deployment (AL_KCNCM_9_1)
- **Academic Year:** 2025

## Documentation

Complete documentation is available in the `Documentation/` directory, including:
- Detailed deployment guides for each option
- ELK Stack configuration guide
- Comparison guide to help choose the right deployment strategy
- Complete deployment solution overview

## License

This project is developed for academic purposes as part of the MSc. Software Design with Cloud Native Computing program.
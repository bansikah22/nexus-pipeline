# Deployment Guide

## Overview

This guide covers the deployment of the Nexus Pipeline Demo application across different environments and platforms. The application is designed to be deployed using Docker containers and can be orchestrated with Kubernetes.

## Prerequisites

### System Requirements

- **Java 21**: Required for running the application
- **Docker**: For containerized deployment
- **Docker Compose**: For local development and testing
- **Kubernetes**: For production deployment (optional)
- **Redis**: For caching (can be deployed with Docker Compose)
- **PostgreSQL**: For production database (optional, H2 for development)

### Infrastructure Requirements

- **CPU**: Minimum 2 cores, recommended 4+ cores
- **Memory**: Minimum 4GB RAM, recommended 8GB+ RAM
- **Storage**: Minimum 20GB, recommended 50GB+ for logs and data
- **Network**: Stable internet connection for Maven dependencies

## Deployment Options

### 1. Local Development with Docker Compose

The easiest way to get started is using the provided Docker Compose setup.

#### Quick Start

```bash
# Clone the repository
git clone <repository-url>
cd nexus-pipeline

# Run the setup script
./setup.sh

# Or manually start services
docker-compose up -d
```

#### Services Included

- **Application**: Spring Boot application on port 8082
- **Jenkins**: CI/CD server on port 8080
- **Nexus Repository**: Artifact repository on port 8081
- **Nexus IQ**: Security scanning on port 8070
- **Redis**: Caching layer on port 6379

#### Access Points

- Application: http://localhost:8082
- Swagger UI: http://localhost:8082/swagger-ui.html
- Jenkins: http://localhost:8080
- Nexus Repository: http://localhost:8081
- Nexus IQ: http://localhost:8070

### 2. Production Deployment with Kubernetes

#### Prerequisites

- Kubernetes cluster (1.24+)
- kubectl configured
- Helm (optional, for easier deployment)

#### Deployment Steps

1. **Create Namespace**

```bash
kubectl create namespace nexus-pipeline
kubectl config set-context --current --namespace=nexus-pipeline
```

2. **Create ConfigMap for Application Configuration**

```bash
kubectl apply -f k8s/configmap.yaml
```

3. **Create Secrets**

```bash
kubectl create secret generic app-secrets \
  --from-literal=db-password=your-db-password \
  --from-literal=jwt-secret=your-jwt-secret
```

4. **Deploy Application**

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml
```

5. **Verify Deployment**

```bash
kubectl get pods
kubectl get services
kubectl get ingress
```

#### Kubernetes Manifests

The `k8s/` directory contains the following manifests:

- `deployment.yaml`: Application deployment
- `service.yaml`: Service configuration
- `ingress.yaml`: Ingress configuration
- `configmap.yaml`: Application configuration
- `secrets.yaml`: Sensitive data

### 3. Cloud Platform Deployment

#### AWS EKS

1. **Create EKS Cluster**

```bash
eksctl create cluster \
  --name nexus-pipeline-cluster \
  --region us-west-2 \
  --nodegroup-name standard-workers \
  --node-type t3.medium \
  --nodes 3 \
  --nodes-min 1 \
  --nodes-max 4
```

2. **Deploy Application**

```bash
kubectl apply -f k8s/
```

3. **Configure Load Balancer**

```bash
kubectl apply -f k8s/aws-load-balancer.yaml
```

#### Google Cloud GKE

1. **Create GKE Cluster**

```bash
gcloud container clusters create nexus-pipeline-cluster \
  --zone us-central1-a \
  --num-nodes 3 \
  --machine-type e2-medium
```

2. **Deploy Application**

```bash
kubectl apply -f k8s/
```

#### Azure AKS

1. **Create AKS Cluster**

```bash
az aks create \
  --resource-group nexus-pipeline-rg \
  --name nexus-pipeline-cluster \
  --node-count 3 \
  --enable-addons monitoring \
  --generate-ssh-keys
```

2. **Deploy Application**

```bash
kubectl apply -f k8s/
```

## Configuration

### Environment Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `SPRING_PROFILES_ACTIVE` | Spring profile | `default` | No |
| `DB_URL` | Database URL | H2 in-memory | No |
| `DB_USERNAME` | Database username | `sa` | No |
| `DB_PASSWORD` | Database password | `password` | No |
| `REDIS_HOST` | Redis host | `localhost` | No |
| `REDIS_PORT` | Redis port | `6379` | No |
| `JWT_SECRET` | JWT signing secret | Auto-generated | No |
| `SERVER_PORT` | Application port | `8080` | No |

### Database Configuration

#### Development (H2)
```yaml
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
    username: sa
    password: password
```

#### Production (PostgreSQL)
```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/nexus_pipeline
    driver-class-name: org.postgresql.Driver
    username: ${DB_USERNAME}
    password: ${DB_PASSWORD}
```

### Security Configuration

#### JWT Configuration
```yaml
jwt:
  secret: ${JWT_SECRET:your-secret-key}
  expiration: 86400000 # 24 hours
```

#### CORS Configuration
```yaml
cors:
  allowed-origins: "*"
  allowed-methods: "GET,POST,PUT,DELETE,OPTIONS"
  allowed-headers: "*"
```

## Monitoring and Logging

### Health Checks

The application exposes health check endpoints:

- **Liveness**: `/actuator/health/liveness`
- **Readiness**: `/actuator/health/readiness`
- **Overall**: `/actuator/health`

### Metrics

Prometheus metrics are available at `/actuator/prometheus`:

- JVM metrics
- HTTP request metrics
- Database connection metrics
- Custom business metrics

### Logging

#### Log Configuration
```yaml
logging:
  level:
    com.bansikah: INFO
    org.springframework: WARN
    org.hibernate.SQL: DEBUG
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss} - %msg%n"
    file: "%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg%n"
  file:
    name: logs/application.log
    max-size: 10MB
    max-history: 30
```

#### Log Aggregation

For production, consider using:
- **ELK Stack**: Elasticsearch, Logstash, Kibana
- **Fluentd**: Log collection and forwarding
- **Prometheus + Grafana**: Metrics visualization

## Scaling

### Horizontal Pod Autoscaling (Kubernetes)

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: nexus-pipeline-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: nexus-pipeline-demo
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
```

### Load Balancing

The application supports multiple load balancing strategies:

1. **Round Robin**: Default Kubernetes service load balancing
2. **Session Affinity**: For stateful applications
3. **Custom Load Balancer**: Using cloud provider load balancers

## Backup and Recovery

### Database Backup

#### PostgreSQL Backup
```bash
# Create backup
pg_dump -h localhost -U username -d nexus_pipeline > backup.sql

# Restore backup
psql -h localhost -U username -d nexus_pipeline < backup.sql
```

#### Automated Backup Script
```bash
#!/bin/bash
BACKUP_DIR="/backups"
DATE=$(date +%Y%m%d_%H%M%S)
pg_dump -h $DB_HOST -U $DB_USER -d $DB_NAME > $BACKUP_DIR/backup_$DATE.sql
```

### Application Data Backup

1. **Configuration Files**: Version control
2. **Uploaded Files**: Object storage (S3, GCS, Azure Blob)
3. **Logs**: Centralized logging system

## Security

### Network Security

1. **Firewall Rules**: Restrict access to necessary ports only
2. **VPC**: Use private subnets for application servers
3. **Security Groups**: Configure appropriate ingress/egress rules

### Application Security

1. **HTTPS**: Use TLS certificates for all external communication
2. **Authentication**: Implement proper authentication mechanisms
3. **Authorization**: Role-based access control
4. **Input Validation**: Validate all user inputs
5. **SQL Injection**: Use parameterized queries

### Container Security

1. **Image Scanning**: Scan Docker images for vulnerabilities
2. **Non-root User**: Run containers as non-root user
3. **Resource Limits**: Set CPU and memory limits
4. **Secrets Management**: Use Kubernetes secrets or external secret managers

## Troubleshooting

### Common Issues

#### Application Won't Start
```bash
# Check logs
kubectl logs -f deployment/nexus-pipeline-demo

# Check resource usage
kubectl top pods
```

#### Database Connection Issues
```bash
# Test database connectivity
kubectl exec -it <pod-name> -- nc -zv <db-host> <db-port>

# Check database logs
kubectl logs -f deployment/postgres
```

#### Memory Issues
```bash
# Check memory usage
kubectl top pods

# Check JVM heap
kubectl exec -it <pod-name> -- jstat -gc <pid>
```

### Performance Tuning

#### JVM Tuning
```bash
# Optimize JVM settings
JAVA_OPTS="-Xms512m -Xmx2g -XX:+UseG1GC -XX:MaxGCPauseMillis=200"
```

#### Database Tuning
```sql
-- Optimize PostgreSQL settings
ALTER SYSTEM SET shared_buffers = '256MB';
ALTER SYSTEM SET effective_cache_size = '1GB';
ALTER SYSTEM SET maintenance_work_mem = '64MB';
```

## Maintenance

### Regular Maintenance Tasks

1. **Security Updates**: Regularly update dependencies
2. **Database Maintenance**: Regular vacuum and analyze
3. **Log Rotation**: Implement log rotation policies
4. **Backup Verification**: Test backup restoration procedures
5. **Performance Monitoring**: Monitor application performance

### Update Procedures

1. **Blue-Green Deployment**: Zero-downtime deployments
2. **Rolling Updates**: Gradual deployment updates
3. **Canary Deployments**: Test new versions with subset of users

## Support

For issues and questions:

1. **Documentation**: Check this guide and API documentation
2. **Logs**: Review application and system logs
3. **Monitoring**: Check metrics and health endpoints
4. **Community**: Spring Boot and Kubernetes communities

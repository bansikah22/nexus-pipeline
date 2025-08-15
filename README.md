# Nexus Pipeline Demo

A complete CI/CD pipeline demonstration using Spring Boot, Jenkins, Nexus Repository Manager, and Nexus IQ for security scanning.

## 🏗️ Architecture Overview

This project demonstrates a complete DevOps pipeline with the following components:

```
Developer → Git Repository → Jenkins CI → Nexus IQ → Nexus Repository → Deployment
```

![Architecture](docs/images/nexus-pipeline.png)

### Pipeline Stages

1. **Checkout Code** - Clone repository from Git
2. **Build with Maven** - Compile and package the application
3. **Run Unit Tests** - Execute automated tests
4. **Nexus IQ Scan** - Security and license compliance scanning
5. **Package Application** - Create deployable artifacts
6. **Publish to Nexus** - Store artifacts in Nexus Repository
7. **Deploy** - Deploy to target environment

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose
- Java 21 or higher
- Maven 3.9+
- Git

### 1. Start the Infrastructure

```bash
# Option 1: Use the setup script (recommended)
./setup.sh

# Option 2: Manual start
docker-compose --profile app up -d

# Wait for services to be ready (check with docker-compose ps)
```

### 2. Access the Services

- **Jenkins**: http://localhost:8080
  - Initial admin password: Run `docker-compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword`
- **Nexus Repository**: http://localhost:8081
  - Default credentials: admin/admin123
- **Nexus IQ**: http://localhost:8070
  - Default credentials: admin/admin123
- **Application**: http://localhost:8082

### 3. Build and Test Locally

```bash
# Build the application
mvn clean compile

# Run tests
mvn test

# Package the application
mvn package -DskipTests

# Run the application
java -jar target/nexus-pipeline-demo-1.0.0.jar
```

### 4. Test the Application

```bash
# Health check
curl http://localhost:8082/actuator/health

# API endpoints
curl http://localhost:8082/api/hello
curl http://localhost:8082/api/health
curl http://localhost:8082/api/info
```

## 📋 Setup Instructions

### Jenkins Configuration

1. **Install Required Plugins**:
   - Pipeline
   - Git
   - Maven Integration
   - Docker Pipeline
   - Credentials Binding

2. **Configure Tools**:
   - Go to "Manage Jenkins" → "Global Tool Configuration"
   - Add Maven installation (Maven-3.9.5)
   - Add JDK installation (JDK-21)

3. **Create Credentials**:
   - Go to "Manage Jenkins" → "Manage Credentials"
   - Add Nexus credentials (ID: nexus-credentials)

4. **Create Pipeline Job**:
   - Create new Pipeline job
   - Configure to use Jenkinsfile from SCM
   - Set up webhook for automatic triggering

### Nexus Repository Setup

1. **Create Repositories**:
   - maven-central (proxy)
   - maven-releases (hosted)
   - maven-snapshots (hosted)
   - docker-registry (hosted)

2. **Configure Maven Settings**:
   - Use the provided `settings.xml`
   - Update credentials as needed

### Nexus IQ Setup

1. **Create Application**:
   - Application ID: `nexus-pipeline-demo`
   - Organization: Your organization

2. **Configure Policies**:
   - Security vulnerabilities
   - License compliance
   - Quality gates

## 🔧 Configuration

### Environment Variables

```bash
# Nexus Repository
NEXUS_REPO_URL=http://localhost:8081
NEXUS_REPO_USERNAME=admin
NEXUS_REPO_PASSWORD=admin123

# Nexus IQ
NEXUS_IQ_SERVER_URL=http://localhost:8070
NEXUS_IQ_USERNAME=admin
NEXUS_IQ_PASSWORD=admin123
NEXUS_IQ_APPLICATION_ID=nexus-pipeline-demo
```

### Maven Configuration

The `pom.xml` includes:
- Spring Boot 3.2.0 with Java 21
- Spring Boot Actuator for monitoring
- Nexus IQ Maven plugin
- Maven deployment configuration
- Test configuration

### Docker Configuration

- Multi-stage Dockerfile for optimized builds
- Health checks
- Non-root user for security
- JRE-only runtime image

## 📊 Monitoring and Health Checks

### Application Endpoints

- `/actuator/health` - Application health
- `/actuator/info` - Application information
- `/actuator/metrics` - Application metrics
- `/api/hello` - Hello endpoint
- `/api/health` - Custom health check
- `/api/info` - Application information

### Infrastructure Health

```bash
# Check all services
docker-compose ps

# View logs
docker-compose logs -f [service-name]

# Health checks
curl http://localhost:8081/service/rest/v1/status  # Nexus
curl http://localhost:8070/ping                    # Nexus IQ
curl http://localhost:8080/login                   # Jenkins
```

## 🛡️ Security Features

- **Nexus IQ Security Scanning**: Vulnerability detection
- **License Compliance**: Open source license validation
- **Policy Enforcement**: Quality gates and approvals
- **Secure Credentials**: Jenkins credential management
- **Non-root Containers**: Docker security best practices

## 🔄 Pipeline Workflow

1. **Development**: Developer commits code to Git
2. **Trigger**: Webhook triggers Jenkins pipeline
3. **Build**: Maven compiles and packages application
4. **Test**: Unit tests ensure code quality
5. **Scan**: Nexus IQ checks for security issues
6. **Package**: Create deployable artifacts
7. **Publish**: Store in Nexus Repository
8. **Deploy**: Deploy to target environment

## 📈 Architecture Overview

The Nexus Pipeline Demo follows a modern CI/CD architecture:

```
Developer → Git Repository → Jenkins CI → Nexus IQ → Nexus Repository → Deployment
```

### Pipeline Stages

1. **Checkout**: Code retrieval from Git
2. **Build**: Maven compilation and packaging
3. **Test**: Unit test execution
4. **Scan**: Security and license scanning (Nexus IQ)
5. **Package**: Create deployable artifacts
6. **Publish**: Store in Nexus Repository
7. **Deploy**: Deploy to target environment

## 📚 Documentation

Comprehensive documentation is available in the `docs/` directory:

- **API Documentation**: `docs/API_DOCUMENTATION.md` - Complete API reference
- **Deployment Guide**: `docs/DEPLOYMENT_GUIDE.md` - Production deployment instructions
- **Nexus IQ Setup**: `docs/NEXUS_IQ_SETUP.md` - Security scanning configuration

## 🐛 Troubleshooting

### Common Issues

1. **Port Conflicts**: Ensure ports 8080, 8081, 8070 are available
2. **Memory Issues**: Increase Docker memory allocation
3. **Permission Issues**: Check Docker volume permissions
4. **Network Issues**: Ensure containers can communicate
5. **Nexus IQ Plugin**: The Nexus IQ Maven plugin is currently disabled due to availability issues. See `docs/NEXUS_IQ_SETUP.md` for details and alternatives.

### Logs and Debugging

```bash
# View all logs
docker-compose logs

# View specific service logs
docker-compose logs jenkins
docker-compose logs nexus
docker-compose logs nexus-iq

# Access container shell
docker-compose exec jenkins bash
docker-compose exec nexus bash
```

## 📚 Additional Resources

- [Nexus Repository Documentation](https://help.sonatype.com/repomanager3)
- [Nexus IQ Documentation](https://help.sonatype.com/iqserver)
- [Jenkins Pipeline Documentation](https://www.jenkins.io/doc/book/pipeline/)
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the [MIT License - see the LICENSE file for details](./LICENSE).

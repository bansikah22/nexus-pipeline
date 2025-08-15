#!/bin/bash

# Nexus Pipeline Demo Setup Script
# This script helps set up the complete Nexus pipeline infrastructure

set -e

echo "Setting up Nexus Pipeline Demo..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
    
    # Check Java
    if ! command -v java &> /dev/null; then
        print_warning "Java is not installed. You'll need Java 21+ for local development."
    else
        JAVA_VERSION=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2 | cut -d'.' -f1)
        if [ "$JAVA_VERSION" -lt 21 ]; then
            print_warning "Java version $JAVA_VERSION detected. Java 21+ is recommended."
        else
            print_success "Java $JAVA_VERSION detected"
        fi
    fi
    
    # Check Maven
    if ! command -v mvn &> /dev/null; then
        print_warning "Maven is not installed. You'll need Maven 3.9+ for local development."
    else
        print_success "Maven detected"
    fi
    
    print_success "Prerequisites check completed"
}

# Start infrastructure
start_infrastructure() {
    print_status "Starting infrastructure services..."
    
    # Stop any existing containers
    docker-compose down 2>/dev/null || true
    
    # Start services (including application)
    docker-compose --profile app up -d
    
    print_success "Infrastructure services started"
    print_status "Waiting for services to be ready..."
    
    # Wait for services to be ready
    sleep 30
    
    # Check service status
    check_service_status
}

# Check service status
check_service_status() {
    print_status "Checking service status..."
    
    # Check Nexus Repository
    if curl -s http://localhost:8081/service/rest/v1/status > /dev/null; then
        print_success "Nexus Repository is running on http://localhost:8081"
    else
        print_warning "Nexus Repository is starting up..."
    fi
    
    # Check Nexus IQ
    if curl -s http://localhost:8070/ping > /dev/null; then
        print_success "Nexus IQ is running on http://localhost:8070"
    else
        print_warning "Nexus IQ is starting up..."
    fi
    
    # Check Jenkins
    if curl -s http://localhost:8080/login > /dev/null; then
        print_success "Jenkins is running on http://localhost:8080"
    else
        print_warning "Jenkins is starting up..."
    fi
}

# Build application
build_application() {
    print_status "Building Spring Boot application..."
    
    if command -v mvn &> /dev/null; then
        mvn clean compile
        print_success "Application compiled successfully"
        
        mvn test
        print_success "Tests passed"
        
        mvn package -DskipTests
        print_success "Application packaged successfully"
    else
        print_warning "Maven not found. Skipping local build."
    fi
}

# Display access information
display_access_info() {
    echo ""
    echo "Setup completed successfully!"
    echo ""
    echo "Access Information:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Jenkins:        http://localhost:8080"
    echo "Nexus Repository: http://localhost:8081"
    echo "Nexus IQ:       http://localhost:8070"
    echo "Application:    http://localhost:8082"
    echo ""
    echo "Default Credentials:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Nexus Repository: admin / admin123"
    echo "Nexus IQ:        admin / admin123"
    echo ""
    echo "Next Steps:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "1. Get Jenkins admin password: docker-compose logs jenkins"
    echo "2. Configure Jenkins plugins and tools"
    echo "3. Set up your Git repository webhook"
    echo "4. Create a Jenkins pipeline job"
    echo "5. Push code to trigger the pipeline"
    echo ""
    echo "Documentation: README.md"
    echo "Architecture: architecture.puml"
    echo ""
}

# Main execution
main() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Nexus Pipeline Demo Setup"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    check_prerequisites
    echo ""
    
    start_infrastructure
    echo ""
    
    build_application
    echo ""
    
    display_access_info
}

# Run main function
main "$@"

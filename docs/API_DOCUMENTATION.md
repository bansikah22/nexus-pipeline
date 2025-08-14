# API Documentation

## Overview

The Nexus Pipeline Demo application provides a simple REST API for demonstrating the Nexus pipeline integration. The API is built with Spring Boot 3.2.0 and Java 21, featuring:

- **Simple Endpoints**: Basic REST endpoints for demonstration
- **Health Monitoring**: Application health and status endpoints
- **Java 21 Features**: Demonstrates modern Java capabilities
- **Actuator Integration**: Built-in monitoring and metrics
- **Clean Architecture**: Simple, maintainable code structure

## Base URL

```
http://localhost:8082/api
```

## Authentication

The application does not require authentication for API endpoints, making it simple to test and demonstrate.

## API Endpoints

### Hello Endpoint

#### Get Hello Message
```http
GET /api/hello
```

**Response:**
```json
{
  "message": "Hello from Nexus Pipeline Demo!",
  "timestamp": "2024-01-01T10:00:00",
  "version": "1.0.0",
  "status": "success",
  "javaVersion": "21.0.1"
}
```

### Health Endpoint

#### Get Application Health
```http
GET /api/health
```

**Response:**
```json
{
  "status": "UP",
  "timestamp": "2024-01-01T10:00:00",
  "application": "nexus-pipeline-demo",
  "environment": "development"
}
```

### Info Endpoint

#### Get Application Information
```http
GET /api/info
```

**Response:**
```json
{
  "name": "Nexus Pipeline Demo",
  "description": "A simple Spring Boot application for Nexus pipeline demonstration",
  "version": "1.0.0",
  "javaVersion": "21.0.1",
  "springBootVersion": "3.2.0",
  "author": "Bansikah"
}
```

## Error Responses

### Not Found Error
```http
HTTP/1.1 404 Not Found
```

### Bad Request Error
```http
HTTP/1.1 400 Bad Request
{
  "error": "Invalid request"
}
```

## Monitoring

The application exposes several monitoring endpoints:

- **Health Check**: `/actuator/health`
- **Application Info**: `/actuator/info`
- **Metrics**: `/actuator/metrics`

## Testing

### Sample API Calls

#### Get Hello Message
```bash
curl -X GET http://localhost:8082/api/hello
```

#### Get Health Status
```bash
curl -X GET http://localhost:8082/api/health
```

#### Get Application Info
```bash
curl -X GET http://localhost:8082/api/info
```

#### Get Actuator Health
```bash
curl -X GET http://localhost:8082/actuator/health
```

## Response Format

All API responses follow a consistent JSON format:

```json
{
  "field1": "value1",
  "field2": "value2",
  "timestamp": "2024-01-01T10:00:00"
}
```

## Status Codes

- **200 OK**: Request successful
- **400 Bad Request**: Invalid request
- **404 Not Found**: Resource not found
- **500 Internal Server Error**: Server error

## Development Notes

This is a demonstration application for Nexus pipeline integration. The API is intentionally simple to focus on the CI/CD pipeline aspects rather than complex business logic.

For production applications, consider adding:
- Input validation
- Error handling
- Logging
- Security measures
- Rate limiting
- Caching

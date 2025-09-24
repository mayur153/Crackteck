# 🚀 CrackTech - Flutter SDUI + Laravel + Docker Monorepo

[![CI/CD Pipeline](https://github.com/mayur153/Crackteck/workflows/CrackTech%20CI/CD%20Pipeline/badge.svg)](https://github.com/mayur153/Crackteck/actions)
[![Flutter Tests](https://github.com/mayur153/Crackteck/workflows/Flutter%20CI/CD/badge.svg)](https://github.com/mayur153/Crackteck/actions)
[![Laravel Tests](https://github.com/mayur153/Crackteck/workflows/Laravel%20CI/CD/badge.svg)](https://github.com/mayur153/Crackteck/actions)
[![Security Scan](https://github.com/mayur153/Crackteck/workflows/Security%20Scanning/badge.svg)](https://github.com/mayur153/Crackteck/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A comprehensive business management application built with Flutter SDUI frontend, Laravel backend, and Docker containerization. Features role-based authentication, sales dashboard, lead management, follow-up tracking, meeting management, and profile management.

## 📋 Table of Contents

- [🏗️ Architecture](#️-architecture)
- [🚀 Quick Start](#-quick-start)
- [📁 Project Structure](#-project-structure)
- [🔧 Development Setup](#-development-setup)
- [🐳 Docker Deployment](#-docker-deployment)
- [🔄 CI/CD Pipeline](#-cicd-pipeline)
- [🧪 Testing](#-testing)
- [📚 API Documentation](#-api-documentation)
- [🔒 Security](#-security)
- [📊 Monitoring](#-monitoring)
- [🤝 Contributing](#-contributing)

## 🏗️ Architecture

### Technology Stack

- **Frontend**: Flutter 3.16+ with Server-Driven UI (SDUI) using Stac package
- **Backend**: Laravel 10+ with PHP 8.2+
- **Database**: MySQL 8.0
- **Cache**: Redis 7
- **Infrastructure**: Docker & Docker Compose
- **CI/CD**: GitHub Actions
- **Monitoring**: Prometheus, Grafana, ELK Stack

### Monorepo Structure

```
project_cracktech/
├── frontend/           # Flutter SDUI application
├── backend/            # Laravel API backend
├── infra/              # Docker configurations
├── docs/               # Documentation
├── .github/            # GitHub Actions workflows
└── README.md           # This file
```

### Key Features

- 🎯 **Role-Based Authentication** - Field Executive, Delivery Person, Sales Person
- 📊 **Sales Person Dashboard** - Comprehensive dashboard with tasks and analytics
- 👥 **Lead Management** - Complete lead lifecycle management
- 📞 **Follow-Up Management** - Systematic follow-up tracking
- 🤝 **Meeting Management** - Meeting scheduling and management
- 👤 **Profile Management** - User profile and settings
- 🔄 **Server-Driven UI** - Dynamic UI rendering from backend schemas
- 🐳 **Containerized Deployment** - Docker-based infrastructure
- 🚀 **CI/CD Pipeline** - Automated testing, building, and deployment

## 🚀 Quick Start

### Prerequisites

- Docker & Docker Compose
- Git
- Node.js 18+ (for development)
- Flutter 3.16+ (for development)
- PHP 8.2+ (for development)

### 1. Clone Repository

```bash
git clone https://github.com/mayur153/Crackteck.git
cd Crackteck
```

### 2. Environment Setup

```bash
# Copy environment file
cp infra/.env.example infra/.env

# Update environment variables
nano infra/.env
```

### 3. Start with Docker

```bash
# Start all services
docker-compose -f infra/docker-compose.yml up -d

# Check service status
docker-compose -f infra/docker-compose.yml ps
```

### 4. Access Applications

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8000
- **Database**: localhost:3306
- **Redis**: localhost:6379

## 📁 Project Structure

```
project_cracktech/
├── frontend/                           # Flutter Application
│   ├── lib/
│   │   ├── screens/                   # SDUI Screens
│   │   │   ├── sales_dashboard_screen.dart
│   │   │   ├── leads_screen.dart
│   │   │   ├── follow_up_screen.dart
│   │   │   ├── meeting_screen.dart
│   │   │   └── profile_screen.dart
│   │   ├── widgets/                   # Reusable Widgets
│   │   └── main.dart                  # App Entry Point
│   ├── pubspec.yaml                   # Flutter Dependencies
│   └── test/                          # Flutter Tests
├── backend/                           # Laravel Application
│   ├── app/                          # Application Logic
│   ├── routes/                       # API Routes
│   ├── database/                     # Migrations & Seeders
│   ├── tests/                        # Laravel Tests
│   ├── composer.json                 # PHP Dependencies
│   └── simple_server.php             # Development Server
├── infra/                            # Infrastructure
│   ├── docker/                       # Docker Configurations
│   │   ├── frontend/                 # Frontend Docker Setup
│   │   └── backend/                  # Backend Docker Setup
│   ├── docker-compose.yml            # Complete Infrastructure
│   └── .env.example                  # Environment Template
├── docs/                             # Documentation
│   ├── api/                          # API Documentation
│   ├── deployment/                   # Deployment Guides
│   └── development/                  # Development Guides
├── .github/                          # GitHub Actions
│   └── workflows/                    # CI/CD Workflows
│       ├── main.yml                  # Main CI/CD Pipeline
│       ├── flutter.yml               # Flutter-specific CI/CD
│       ├── laravel.yml               # Laravel-specific CI/CD
│       └── security.yml              # Security Scanning
├── .gitignore                        # Git Ignore Rules
└── README.md                         # Project Documentation
```

## 🔧 Development Setup

### Frontend Development

```bash
cd frontend

# Install dependencies
flutter pub get

# Run in development mode
flutter run -d chrome

# Run tests
flutter test

# Build for production
flutter build web
```

### Backend Development

```bash
cd backend

# Install dependencies
composer install

# Start development server
php -S localhost:8000 simple_server.php

# Run tests
php artisan test

# Run migrations
php artisan migrate
```

## 🐳 Docker Deployment

### Development Environment

```bash
# Start development environment
docker-compose -f infra/docker-compose.yml up -d

# View logs
docker-compose -f infra/docker-compose.yml logs -f

# Stop services
docker-compose -f infra/docker-compose.yml down
```

### Production Environment

```bash
# Build production images
docker-compose -f infra/docker-compose.yml build

# Deploy to production
docker-compose -f infra/docker-compose.yml up -d --scale backend=3
```

### Health Checks

```bash
# Check frontend health
curl http://localhost:3000/health

# Check backend health
curl http://localhost:8000/api/health

# Check database connection
docker exec cracktech-database mysqladmin ping
```

## 🔄 CI/CD Pipeline

### GitHub Actions Workflows

1. **Main CI/CD Pipeline** (`.github/workflows/main.yml`)
   - Code quality checks
   - Automated testing
   - Security scanning
   - Docker image building
   - Deployment to staging/production

2. **Flutter CI/CD** (`.github/workflows/flutter.yml`)
   - Flutter analysis and formatting
   - Unit and integration tests
   - Android/iOS/Web builds
   - App store deployments

3. **Laravel CI/CD** (`.github/workflows/laravel.yml`)
   - PHP code quality checks
   - Laravel testing with multiple PHP versions
   - Security audits
   - Performance testing

4. **Security Scanning** (`.github/workflows/security.yml`)
   - Dependency vulnerability scanning
   - Container security scanning
   - Code security analysis
   - Secret scanning

### Deployment Environments

- **Development**: Automatic deployment on `develop` branch
- **Staging**: Automatic deployment on `develop` branch
- **Production**: Manual deployment on `main` branch

### Required Secrets

Configure these secrets in GitHub repository settings:

```
DOCKER_USERNAME          # Docker Hub username
DOCKER_PASSWORD          # Docker Hub password
SLACK_WEBHOOK            # Slack notifications
SNYK_TOKEN              # Snyk security scanning
FIREBASE_SERVICE_ACCOUNT # Firebase deployment
GOOGLE_PLAY_SERVICE_ACCOUNT # Google Play deployment
```

## 🧪 Testing

### Frontend Testing

```bash
cd frontend

# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Widget tests
flutter test test/widget_test.dart

# Coverage report
flutter test --coverage
```

### Backend Testing

```bash
cd backend

# Unit tests
php artisan test --testsuite=Unit

# Feature tests
php artisan test --testsuite=Feature

# Coverage report
vendor/bin/phpunit --coverage-html coverage/
```

### End-to-End Testing

```bash
# Start all services
docker-compose -f infra/docker-compose.yml up -d

# Run E2E tests
npm run test:e2e
```

## 📚 API Documentation

### Base URLs

- **Development**: http://localhost:8000/api
- **Staging**: https://staging-api.cracktech.app/api
- **Production**: https://api.cracktech.app/api

### Key Endpoints

```
GET  /api/ui/sales-dashboard     # Sales dashboard schema
GET  /api/ui/leads-screen        # Leads management schema
GET  /api/ui/follow-up-screen    # Follow-up management schema
GET  /api/ui/meeting-screen      # Meeting management schema
GET  /api/ui/profile-screen      # Profile management schema
POST /api/auth/login             # User authentication
GET  /api/health                 # Health check
```

### Authentication

```bash
# Login request
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com", "password": "password"}'

# Authenticated request
curl -X GET http://localhost:8000/api/ui/sales-dashboard \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 🔒 Security

### Security Features

- 🔐 **Authentication & Authorization** - JWT-based authentication
- 🛡️ **Input Validation** - Comprehensive input sanitization
- 🔒 **HTTPS Enforcement** - SSL/TLS encryption
- 🚫 **Rate Limiting** - API rate limiting and DDoS protection
- 🔍 **Security Headers** - OWASP security headers
- 📊 **Audit Logging** - Comprehensive audit trails

### Security Scanning

- **Dependency Scanning** - Automated vulnerability detection
- **Container Scanning** - Docker image security analysis
- **Code Analysis** - Static code security analysis
- **Secret Detection** - Credential and secret scanning

### Security Best Practices

1. Regular security updates
2. Principle of least privilege
3. Input validation and sanitization
4. Secure coding practices
5. Regular security audits

## 📊 Monitoring

### Monitoring Stack

- **Prometheus** - Metrics collection
- **Grafana** - Visualization and dashboards
- **ELK Stack** - Log aggregation and analysis
- **Health Checks** - Application health monitoring

### Key Metrics

- Application performance
- Database performance
- API response times
- Error rates
- Resource utilization

### Alerts

- High error rates
- Performance degradation
- Security incidents
- Infrastructure issues

## 🤝 Contributing

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Run the test suite
6. Submit a pull request

### Code Standards

- **Flutter**: Follow Dart style guide
- **Laravel**: Follow PSR-12 coding standards
- **Docker**: Follow best practices for containerization
- **Git**: Use conventional commit messages

### Pull Request Process

1. Ensure all tests pass
2. Update documentation
3. Add changelog entry
4. Request code review
5. Address feedback
6. Merge after approval

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Team

- **Mayur Satam** - Lead Developer - [mayursatam6327@gmail.com](mailto:mayursatam6327@gmail.com)

## 🔗 Links

- **Repository**: https://github.com/mayur153/Crackteck
- **Issues**: https://github.com/mayur153/Crackteck/issues
- **Documentation**: https://github.com/mayur153/Crackteck/wiki

---

**Built with ❤️ by the CrackTech Team**

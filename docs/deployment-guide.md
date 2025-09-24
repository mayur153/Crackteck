# 🚀 CrackTech Deployment Guide

This guide provides comprehensive instructions for deploying the CrackTech application using the CI/CD pipeline.

## 📋 Table of Contents

- [🏗️ Infrastructure Overview](#️-infrastructure-overview)
- [🔧 Prerequisites](#-prerequisites)
- [⚙️ Environment Setup](#️-environment-setup)
- [🚀 Deployment Process](#-deployment-process)
- [🔄 CI/CD Pipeline](#-cicd-pipeline)
- [🐳 Docker Deployment](#-docker-deployment)
- [🔍 Monitoring & Health Checks](#-monitoring--health-checks)
- [🔙 Rollback Procedures](#-rollback-procedures)
- [🛠️ Troubleshooting](#️-troubleshooting)

## 🏗️ Infrastructure Overview

### Architecture Components

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Load Balancer │    │   Flutter Web   │    │  Laravel API    │
│     (Nginx)     │◄──►│   (Frontend)    │◄──►│   (Backend)     │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │                       │
                                ▼                       ▼
                       ┌─────────────────┐    ┌─────────────────┐
                       │      Redis      │    │     MySQL       │
                       │   (Cache/Queue) │    │   (Database)    │
                       └─────────────────┘    └─────────────────┘
```

### Technology Stack

- **Frontend**: Flutter Web (SDUI) + Nginx
- **Backend**: Laravel + PHP-FPM + Nginx
- **Database**: MySQL 8.0
- **Cache**: Redis 7
- **Container**: Docker + Docker Compose
- **Orchestration**: GitHub Actions
- **Monitoring**: Prometheus + Grafana

## 🔧 Prerequisites

### Required Tools

- Docker 20.10+
- Docker Compose 2.0+
- Git 2.30+
- GitHub CLI (optional)

### Required Accounts

- GitHub account with repository access
- Docker Hub account (for image registry)
- Server access (staging/production)

### Server Requirements

#### Minimum Requirements
- **CPU**: 2 cores
- **RAM**: 4GB
- **Storage**: 20GB SSD
- **Network**: 100 Mbps

#### Recommended Requirements
- **CPU**: 4 cores
- **RAM**: 8GB
- **Storage**: 50GB SSD
- **Network**: 1 Gbps

## ⚙️ Environment Setup

### 1. Repository Setup

```bash
# Clone repository
git clone https://github.com/mayur153/Crackteck.git
cd Crackteck

# Configure Git
git config user.email "mayursatam6327@gmail.com"
git config user.name "Mayur Satam"
```

### 2. Environment Configuration

```bash
# Copy environment template
cp infra/.env.example infra/.env

# Edit environment variables
nano infra/.env
```

### 3. GitHub Secrets Configuration

Configure the following secrets in GitHub repository settings:

```bash
# Docker Registry
DOCKER_USERNAME=your-docker-username
DOCKER_PASSWORD=your-docker-password

# Server Access
STAGING_SSH_KEY=your-staging-ssh-private-key
STAGING_HOST=staging.cracktech.app
STAGING_USER=deploy

PRODUCTION_SSH_KEY=your-production-ssh-private-key
PRODUCTION_HOST=cracktech.app
PRODUCTION_USER=deploy

# Notifications
SLACK_WEBHOOK=your-slack-webhook-url

# Security
SNYK_TOKEN=your-snyk-token
GITLEAKS_LICENSE=your-gitleaks-license

# Mobile Deployment
FIREBASE_SERVICE_ACCOUNT=your-firebase-service-account-json
GOOGLE_PLAY_SERVICE_ACCOUNT=your-google-play-service-account-json
```

## 🚀 Deployment Process

### Automatic Deployment

#### Staging Deployment
```bash
# Push to develop branch triggers automatic staging deployment
git checkout develop
git push origin develop
```

#### Production Deployment
```bash
# Push to main branch triggers automatic production deployment
git checkout main
git push origin main
```

### Manual Deployment

#### Using GitHub Actions UI
1. Go to GitHub repository
2. Click "Actions" tab
3. Select "Deployment Pipeline"
4. Click "Run workflow"
5. Select environment and version
6. Click "Run workflow"

#### Using GitHub CLI
```bash
# Deploy to staging
gh workflow run deploy.yml -f environment=staging -f version=latest

# Deploy to production
gh workflow run deploy.yml -f environment=production -f version=v1.0.0
```

### Local Deployment

```bash
# Start all services
docker-compose -f infra/docker-compose.yml up -d

# Check service status
docker-compose -f infra/docker-compose.yml ps

# View logs
docker-compose -f infra/docker-compose.yml logs -f

# Stop services
docker-compose -f infra/docker-compose.yml down
```

## 🔄 CI/CD Pipeline

### Pipeline Stages

1. **Code Quality & Linting**
   - Flutter analysis
   - Laravel code standards
   - Security scanning

2. **Testing**
   - Unit tests
   - Integration tests
   - End-to-end tests

3. **Building**
   - Docker image building
   - Multi-platform builds
   - Image optimization

4. **Security Scanning**
   - Dependency vulnerabilities
   - Container security
   - Secret detection

5. **Deployment**
   - Environment-specific deployment
   - Health checks
   - Rollback on failure

### Workflow Files

- **main.yml**: Main CI/CD pipeline
- **flutter.yml**: Flutter-specific CI/CD
- **laravel.yml**: Laravel-specific CI/CD
- **security.yml**: Security scanning
- **deploy.yml**: Deployment pipeline

### Branch Strategy

```
main (production)
├── develop (staging)
│   ├── feature/user-management
│   ├── feature/api-improvements
│   └── hotfix/critical-bug
└── release/v1.0.0
```

## 🐳 Docker Deployment

### Image Building

```bash
# Build frontend image
docker build -t cracktech-frontend:latest -f infra/docker/frontend/Dockerfile frontend/

# Build backend image
docker build -t cracktech-backend:latest -f infra/docker/backend/Dockerfile backend/

# Build all images
docker-compose -f infra/docker-compose.yml build
```

### Container Management

```bash
# Start specific service
docker-compose -f infra/docker-compose.yml up -d frontend

# Scale backend service
docker-compose -f infra/docker-compose.yml up -d --scale backend=3

# Update service
docker-compose -f infra/docker-compose.yml up -d --no-deps backend

# Restart service
docker-compose -f infra/docker-compose.yml restart backend
```

### Volume Management

```bash
# List volumes
docker volume ls

# Backup database
docker exec cracktech-database mysqldump -u root -p cracktech > backup.sql

# Restore database
docker exec -i cracktech-database mysql -u root -p cracktech < backup.sql
```

## 🔍 Monitoring & Health Checks

### Health Check Endpoints

```bash
# Frontend health
curl http://localhost:3000/health

# Backend health
curl http://localhost:8000/api/health

# Database health
docker exec cracktech-database mysqladmin ping

# Redis health
docker exec cracktech-redis redis-cli ping
```

### Service Monitoring

```bash
# Check service status
docker-compose -f infra/docker-compose.yml ps

# View resource usage
docker stats

# Check logs
docker-compose -f infra/docker-compose.yml logs -f --tail=100
```

### Performance Monitoring

- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3001
- **Kibana**: http://localhost:5601

## 🔙 Rollback Procedures

### Automatic Rollback

```bash
# Trigger rollback via GitHub Actions
gh workflow run deploy.yml -f environment=production -f rollback=true
```

### Manual Rollback

```bash
# SSH to server
ssh deploy@cracktech.app

# Navigate to deployment directory
cd /opt/cracktech

# List available backups
ls -la deployment_backup_*.tar.gz

# Restore from backup
tar -xzf deployment_backup_20231201_120000.tar.gz

# Restart services
docker-compose down
docker-compose up -d
```

### Database Rollback

```bash
# List database backups
ls -la backup_*.sql

# Restore database
docker exec -i cracktech-database mysql -u root -p cracktech < backup_20231201_120000.sql

# Restart backend services
docker-compose restart backend
```

## 🛠️ Troubleshooting

### Common Issues

#### 1. Container Won't Start

```bash
# Check container logs
docker logs cracktech-backend

# Check resource usage
docker system df

# Clean up unused resources
docker system prune -a
```

#### 2. Database Connection Issues

```bash
# Check database status
docker exec cracktech-database mysqladmin ping

# Check database logs
docker logs cracktech-database

# Reset database connection
docker-compose restart database backend
```

#### 3. Frontend Build Issues

```bash
# Check Flutter version
flutter --version

# Clean Flutter cache
flutter clean
flutter pub get

# Rebuild frontend image
docker build --no-cache -t cracktech-frontend:latest -f infra/docker/frontend/Dockerfile frontend/
```

#### 4. Backend API Issues

```bash
# Check Laravel logs
docker exec cracktech-backend tail -f /var/log/nginx/error.log

# Clear Laravel cache
docker exec cracktech-backend php artisan cache:clear
docker exec cracktech-backend php artisan config:clear

# Run migrations
docker exec cracktech-backend php artisan migrate --force
```

### Performance Issues

#### High CPU Usage
```bash
# Check container resource usage
docker stats

# Scale backend services
docker-compose up -d --scale backend=3

# Optimize database queries
docker exec cracktech-backend php artisan optimize
```

#### Memory Issues
```bash
# Check memory usage
free -h

# Restart services to free memory
docker-compose restart

# Increase container memory limits
# Edit docker-compose.yml and add memory limits
```

### Security Issues

#### SSL Certificate Issues
```bash
# Check certificate expiry
openssl x509 -in /etc/nginx/ssl/cert.pem -text -noout

# Renew Let's Encrypt certificate
certbot renew --nginx
```

#### Security Scan Failures
```bash
# Run manual security scan
docker run --rm -v "$(pwd)":/project bridgecrew/checkov -d /project

# Update dependencies
docker exec cracktech-backend composer update
docker exec cracktech-frontend flutter pub upgrade
```

### Deployment Failures

#### GitHub Actions Failures
1. Check workflow logs in GitHub Actions
2. Verify secrets configuration
3. Check server connectivity
4. Validate Docker images

#### Server Deployment Issues
```bash
# Check server disk space
df -h

# Check server memory
free -h

# Check Docker daemon
systemctl status docker

# Restart Docker daemon
sudo systemctl restart docker
```

### Emergency Procedures

#### Complete System Recovery
```bash
# Stop all services
docker-compose down

# Remove all containers and volumes
docker system prune -a --volumes

# Restore from backup
tar -xzf complete_backup_latest.tar.gz

# Start services
docker-compose up -d
```

#### Data Recovery
```bash
# Restore database from backup
docker exec -i cracktech-database mysql -u root -p cracktech < latest_backup.sql

# Restore uploaded files
docker cp backup_storage.tar.gz cracktech-backend:/var/www/html/storage/
docker exec cracktech-backend tar -xzf /var/www/html/storage/backup_storage.tar.gz
```

## 📞 Support

For deployment issues and support:

- **Email**: mayursatam6327@gmail.com
- **GitHub Issues**: https://github.com/mayur153/Crackteck/issues
- **Documentation**: https://github.com/mayur153/Crackteck/wiki

---

**Last Updated**: December 2023
**Version**: 1.0.0

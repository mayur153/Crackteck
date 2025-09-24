# CrackTech Frontend Dockerfile
# Multi-stage build for Flutter Web application

# ===================================
# STAGE 1: Build Environment
# ===================================
FROM ubuntu:22.04 AS build-env

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV FLUTTER_VERSION=3.16.0
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="$FLUTTER_HOME/bin:$PATH"

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    wget \
    unzip \
    xz-utils \
    zip \
    libgconf-2-4 \
    gdb \
    libstdc++6 \
    libglu1-mesa \
    fonts-droid-fallback \
    lib32stdc++6 \
    python3 \
    && rm -rf /var/lib/apt/lists/*

# Download and install Flutter
RUN git clone https://github.com/flutter/flutter.git -b stable $FLUTTER_HOME

# Pre-download Flutter dependencies
RUN flutter precache

# Enable Flutter web
RUN flutter config --enable-web

# Set working directory
WORKDIR /app

# Copy pubspec files
COPY pubspec.yaml pubspec.lock ./

# Get Flutter dependencies
RUN flutter pub get

# Copy source code
COPY . .

# Build Flutter web application
RUN flutter build web --release --web-renderer html

# ===================================
# STAGE 2: Production Environment
# ===================================
FROM nginx:alpine AS production

# Install additional packages
RUN apk add --no-cache \
    curl \
    bash

# Copy built web application
COPY --from=build-env /app/build/web /usr/share/nginx/html

# Copy custom nginx configuration
COPY infra/docker/frontend/nginx.conf /etc/nginx/nginx.conf
COPY infra/docker/frontend/default.conf /etc/nginx/conf.d/default.conf

# Create nginx user and set permissions
RUN addgroup -g 1001 -S nginx && \
    adduser -S -D -H -u 1001 -h /var/cache/nginx -s /sbin/nologin -G nginx -g nginx nginx && \
    chown -R nginx:nginx /usr/share/nginx/html && \
    chown -R nginx:nginx /var/cache/nginx && \
    chown -R nginx:nginx /var/log/nginx && \
    chown -R nginx:nginx /etc/nginx/conf.d

# Create health check script
RUN echo '#!/bin/bash' > /usr/local/bin/health-check.sh && \
    echo 'curl -f http://localhost:80/health || exit 1' >> /usr/local/bin/health-check.sh && \
    chmod +x /usr/local/bin/health-check.sh

# Expose port
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD /usr/local/bin/health-check.sh

# Switch to non-root user
USER nginx

# Start nginx
CMD ["nginx", "-g", "daemon off;"]

# ===================================
# LABELS & METADATA
# ===================================
LABEL maintainer="CrackTech Team <mayursatam6327@gmail.com>"
LABEL version="1.0.0"
LABEL description="CrackTech Flutter Frontend Application"
LABEL org.opencontainers.image.title="CrackTech Frontend"
LABEL org.opencontainers.image.description="Flutter SDUI frontend for CrackTech application"
LABEL org.opencontainers.image.version="1.0.0"
LABEL org.opencontainers.image.vendor="CrackTech"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.source="https://github.com/mayur153/Crackteck"

# CrackTech Backend Dockerfile
# Multi-stage build for Laravel application

# ===================================
# STAGE 1: Composer Dependencies
# ===================================
FROM composer:2.6 AS composer-stage

WORKDIR /app

# Copy composer files
COPY composer.json composer.lock ./

# Install dependencies
RUN composer install \
    --no-dev \
    --no-scripts \
    --no-autoloader \
    --prefer-dist \
    --optimize-autoloader

# ===================================
# STAGE 2: Production Environment
# ===================================
FROM php:8.2-fpm-alpine AS production

# Set environment variables
ENV PHP_OPCACHE_ENABLE=1
ENV PHP_OPCACHE_REVALIDATE_FREQ=0
ENV PHP_OPCACHE_VALIDATE_TIMESTAMPS=0
ENV PHP_OPCACHE_MAX_ACCELERATED_FILES=10000
ENV PHP_OPCACHE_MEMORY_CONSUMPTION=192
ENV PHP_OPCACHE_MAX_WASTED_PERCENTAGE=10

# Install system dependencies
RUN apk add --no-cache \
    nginx \
    supervisor \
    curl \
    bash \
    mysql-client \
    zip \
    unzip \
    git \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    libzip-dev \
    icu-dev \
    oniguruma-dev \
    && rm -rf /var/cache/apk/*

# Install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        pdo_mysql \
        mysqli \
        gd \
        zip \
        intl \
        mbstring \
        opcache \
        bcmath \
        exif

# Install Redis extension
RUN pecl install redis \
    && docker-php-ext-enable redis

# Copy PHP configuration
COPY infra/docker/backend/php.ini /usr/local/etc/php/conf.d/custom.ini
COPY infra/docker/backend/opcache.ini /usr/local/etc/php/conf.d/opcache.ini

# Copy Nginx configuration
COPY infra/docker/backend/nginx.conf /etc/nginx/nginx.conf
COPY infra/docker/backend/default.conf /etc/nginx/http.d/default.conf

# Copy Supervisor configuration
COPY infra/docker/backend/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Create application user
RUN addgroup -g 1000 -S www && \
    adduser -u 1000 -D -S -G www www

# Set working directory
WORKDIR /var/www/html

# Copy application code
COPY --chown=www:www . .

# Copy vendor dependencies from composer stage
COPY --from=composer-stage --chown=www:www /app/vendor ./vendor

# Generate optimized autoloader
RUN composer dump-autoload --optimize --classmap-authoritative

# Set permissions
RUN chown -R www:www /var/www/html \
    && chmod -R 755 /var/www/html \
    && chmod -R 775 storage bootstrap/cache \
    && chown -R www:www storage bootstrap/cache

# Create necessary directories
RUN mkdir -p /var/log/nginx /var/log/php-fpm /run/nginx \
    && chown -R www:www /var/log/nginx /var/log/php-fpm /run/nginx

# Create health check script
RUN echo '#!/bin/bash' > /usr/local/bin/health-check.sh \
    && echo 'curl -f http://localhost:80/api/health || exit 1' >> /usr/local/bin/health-check.sh \
    && chmod +x /usr/local/bin/health-check.sh

# Create startup script
RUN echo '#!/bin/bash' > /usr/local/bin/start.sh \
    && echo 'php artisan config:cache' >> /usr/local/bin/start.sh \
    && echo 'php artisan route:cache' >> /usr/local/bin/start.sh \
    && echo 'php artisan view:cache' >> /usr/local/bin/start.sh \
    && echo 'php artisan migrate --force' >> /usr/local/bin/start.sh \
    && echo 'supervisord -c /etc/supervisor/conf.d/supervisord.conf' >> /usr/local/bin/start.sh \
    && chmod +x /usr/local/bin/start.sh

# Expose port
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD /usr/local/bin/health-check.sh

# Switch to application user
USER www

# Start services
CMD ["/usr/local/bin/start.sh"]

# ===================================
# LABELS & METADATA
# ===================================
LABEL maintainer="CrackTech Team <mayursatam6327@gmail.com>"
LABEL version="1.0.0"
LABEL description="CrackTech Laravel Backend Application"
LABEL org.opencontainers.image.title="CrackTech Backend"
LABEL org.opencontainers.image.description="Laravel API backend for CrackTech application"
LABEL org.opencontainers.image.version="1.0.0"
LABEL org.opencontainers.image.vendor="CrackTech"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.source="https://github.com/mayur153/Crackteck"

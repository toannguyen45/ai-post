FROM php:8.4-fpm

# --------------------------------------------------
# Environment
# --------------------------------------------------
ENV DEBIAN_FRONTEND=noninteractive \
    COMPOSER_ALLOW_SUPERUSER=1 \
    COMPOSER_HOME=/composer \
    PATH="$PATH:/composer/vendor/bin"

# --------------------------------------------------
# System dependencies
# --------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    curl \
    ca-certificates \
    libzip-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libonig-dev \
    libicu-dev \
    libpq-dev \
    libxml2-dev \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install -j"$(nproc)" \
    gd \
    pdo \
    pdo_pgsql \
    mbstring \
    bcmath \
    intl \
    zip \
    xml \
 && pecl install redis \
 && docker-php-ext-enable redis \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# --------------------------------------------------
# Composer
# --------------------------------------------------
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# --------------------------------------------------
# App
# --------------------------------------------------
WORKDIR /var/www/html

# --------------------------------------------------
# Composer install (NO SCRIPTS – CỰC KỲ QUAN TRỌNG)
# --------------------------------------------------
COPY composer.json composer.lock* ./

RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --no-scripts \
    --no-progress

# --------------------------------------------------
# Copy source
# --------------------------------------------------
COPY . .

# --------------------------------------------------
# Permissions
# --------------------------------------------------
RUN chown -R www-data:www-data storage bootstrap/cache

# --------------------------------------------------
# Start
# --------------------------------------------------
EXPOSE 9000
CMD ["php-fpm"]

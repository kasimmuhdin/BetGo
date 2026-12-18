FROM php:8.3-apache-bookworm

WORKDIR /var/www/html

# System packages + PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    git unzip ca-certificates \
    libicu-dev libzip-dev libpng-dev libjpeg62-turbo-dev \
    libfreetype6-dev libwebp-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql exif pcntl bcmath gd intl zip opcache \
    && rm -rf /var/lib/apt/lists/*

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Node (for the Vite build)
COPY --from=node:22-bookworm-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=node:22-bookworm-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm

# Apache: enable modules, use our vhost, listen on 10000
RUN a2enmod rewrite headers
COPY docker/apache-vhost.conf /etc/apache2/sites-available/000-default.conf
RUN sed -i 's/\r$//' /etc/apache2/sites-available/000-default.conf \
    && sed -i 's/Listen 80/Listen 10000/' /etc/apache2/ports.conf

# Application
COPY . .

# Laravel writable dirs
RUN mkdir -p storage/framework/cache storage/framework/sessions \
        storage/framework/views storage/logs bootstrap/cache

# PHP dependencies (no dev packages like Boost/Pest/Pint)
RUN composer install --no-dev --no-interaction --prefer-dist \
        --optimize-autoloader --no-scripts \
    && php artisan package:discover --ansi \
    && php artisan filament:assets --ansi

# Frontend build (Tailwind + Vite)
RUN npm ci && npm run build && rm -rf node_modules

# Permissions
RUN chown -R www-data:www-data storage bootstrap/cache public \
    && chmod -R ug+rwx storage bootstrap/cache

# Startup script
COPY docker/start.sh /usr/local/bin/start.sh
RUN sed -i 's/\r$//' /usr/local/bin/start.sh && chmod +x /usr/local/bin/start.sh

EXPOSE 10000
CMD ["start.sh"]
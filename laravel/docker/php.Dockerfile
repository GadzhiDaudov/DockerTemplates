ARG PHP_IMAGE=php:8.5.13-fpm-bookworm
ARG COMPOSER_IMAGE=composer:2.11.3
ARG NODE_IMAGE=node:26.14.0-bookworm-slim
ARG NGINX_IMAGE=nginx:1.30.8-alpine-slim
FROM ${COMPOSER_IMAGE} AS composer
FROM ${PHP_IMAGE} AS runtime
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends libfreetype6-dev libicu-dev libjpeg62-turbo-dev libpng-dev libzip-dev; \
    docker-php-ext-configure gd --with-freetype --with-jpeg; \
    docker-php-ext-install -j"$(nproc)" bcmath gd intl pcntl pdo_mysql zip; \
    apt-mark manual libfreetype6 libicu72 libjpeg62-turbo libpng16-16 libzip4; \
    apt-get purge -y --auto-remove libfreetype6-dev libicu-dev libjpeg62-turbo-dev libpng-dev libzip-dev; \
    rm -rf /var/lib/apt/lists/*
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
WORKDIR /var/www/html
COPY --chmod=755 entrypoint.sh /usr/local/bin/laravel-entrypoint
ENTRYPOINT ["laravel-entrypoint"]
CMD ["php-fpm"]

FROM runtime AS dev
COPY --from=composer /usr/bin/composer /usr/local/bin/composer
ENV COMPOSER_HOME=/tmp/composer

FROM ${NODE_IMAGE} AS assets
WORKDIR /app
COPY --from=app_source . .
RUN npm ci && npm run build

FROM dev AS dependencies
COPY --from=app_source --chown=www-data:www-data . .
RUN chown www-data:www-data /var/www/html
USER www-data
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader \
    && composer check-platform-reqs --no-dev \
    && mkdir -p storage/app/private storage/app/public storage/framework/cache/data \
       storage/framework/sessions storage/framework/views storage/logs \
    && ln -sfnT ../storage/app/public public/storage \
    && rm -rf tests phpunit.xml phpunit.xml.dist .env.example .npmrc

FROM runtime AS release
COPY --from=dependencies /var/www/html/ ./
COPY --from=assets /app/public/build ./public/build
USER www-data

FROM ${NGINX_IMAGE} AS web
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=release /var/www/html/public /var/www/html/public

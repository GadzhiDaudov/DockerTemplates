# syntax=docker/dockerfile:1
ARG PHP_IMAGE=php:8.5.13-apache-trixie@sha256:256c25149bca6639f538ece3c5dda90684409227dec546b87ca174950569b8f1
ARG COMPOSER_IMAGE=composer:2.11.3@sha256:5b2137f112f939a92788ceb5e55f54859d9dbf467a44037cf7760bdda949f365
FROM ${COMPOSER_IMAGE} AS composer
FROM ${PHP_IMAGE} AS extensions
RUN apt-get update \
    && apt-get install -y --no-install-recommends libfreetype6-dev libjpeg62-turbo-dev libpng-dev libzip-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j4 gd mysqli zip \
    && mkdir /out \
    && cp "$(php-config --extension-dir)"/gd.so "$(php-config --extension-dir)"/mysqli.so "$(php-config --extension-dir)"/zip.so /out/

FROM ${PHP_IMAGE} AS runtime
COPY --from=extensions /out /opt/opencart-extensions
RUN apt-get update \
    && apt-get install -y --no-install-recommends libfreetype6 libjpeg62-turbo libpng16-16t64 libzip5 \
    && rm -rf /var/lib/apt/lists/* \
    && mv /opt/opencart-extensions/*.so "$(php-config --extension-dir)/" \
    && rmdir /opt/opencart-extensions \
    && docker-php-ext-enable gd mysqli zip \
    && a2enmod rewrite headers \
    && install -d -o www-data -g www-data -m 0750 /var/www/storage \
        /var/www/storage/backup /var/www/storage/cache /var/www/storage/download \
        /var/www/storage/logs /var/www/storage/marketplace /var/www/storage/session /var/www/storage/upload \
    && ln -s /var/www/html/system/storage/vendor /var/www/storage/vendor \
    && install -d -o www-data -g www-data -m 0755 /var/www/html/image/catalog /var/www/html/image/cache
COPY docker/opencart.conf /etc/apache2/conf-available/opencart.conf
COPY docker/opencart.ini /usr/local/etc/php/conf.d/opencart.ini
COPY docker/bootstrap.php /usr/local/share/opencart/
RUN a2enconf opencart

FROM runtime AS dev
COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY docker/install.php /usr/local/share/opencart/

FROM runtime AS release
COPY docker/production-check.php /usr/local/share/opencart/
COPY --from=app / /var/www/html/
COPY docker/config.php /var/www/html/config.php
COPY docker/config.php /var/www/html/admin/config.php
RUN test -f /var/www/html/system/storage/vendor/autoload.php \
    && test ! -e /var/www/html/install \
    && chown -R www-data:www-data /var/www/html/image/catalog

ARG WORDPRESS_IMAGE=wordpress:7.1.5-php8.5-apache
FROM ${WORDPRESS_IMAGE} AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends mariadb-client \
    && rm -rf /var/lib/apt/lists/*

ADD --chmod=755 --checksum=sha256:c34f478b7094c3495aa52b03dc8a1957cd8edbfe22c619b45d0796a1f3d35f99 https://github.com/wp-cli/wp-cli/releases/download/v3.0.0/wp-cli-3.0.0.phar /usr/local/bin/wp
COPY wp-config.php /usr/src/wordpress/wp-config.php
COPY wordpress-php.ini /usr/local/etc/php/conf.d/wordpress-template.ini

FROM runtime AS dev
COPY wordpress-apache.conf /etc/apache2/conf-available/wordpress-template.conf
RUN a2enconf wordpress-template

FROM runtime AS release
WORKDIR /usr/src/wordpress
COPY --from=site_content /themes/ wp-content/themes/
COPY --from=site_content /plugins/ wp-content/plugins/
COPY wordpress-apache.conf /etc/apache2/conf-available/wordpress-template.conf
RUN sed -i 's|/var/www/html|/usr/src/wordpress|g' \
        /etc/apache2/sites-available/000-default.conf \
        /etc/apache2/conf-available/wordpress-template.conf \
    && a2enconf wordpress-template \
    && install -d -o www-data -g www-data -m 0755 wp-content/uploads

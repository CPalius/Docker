FROM php:8.4-apache

# The release package from the official update server, pinned by its SHA-256.
# To ship a new version, change both values (they are in latest.json).
ARG CPALIUS_VERSION=2.2.72
ARG CPALIUS_SHA256=9f9e2664a8f713442cd1286750f3dc720fbeb3278ff1656cfe600d17d05da27f

LABEL org.opencontainers.image.title="CPalius CMF" \
      org.opencontainers.image.version="${CPALIUS_VERSION}" \
      org.opencontainers.image.source="https://github.com/CPalius/Docker" \
      org.opencontainers.image.url="https://github.com/CPalius/CPalius-Core"

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libicu-dev libzip-dev libpng-dev libjpeg62-turbo-dev libfreetype6-dev libwebp-dev unzip \
        libmemcached-dev zlib1g-dev libssl-dev; \
    docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp; \
    docker-php-ext-install -j"$(nproc)" pdo_mysql intl zip gd opcache; \
    # The production cache config (cp-core/config/packages/cache.yaml) needs both.
    yes '' | pecl install redis memcached; \
    docker-php-ext-enable redis memcached; \
    rm -rf /tmp/pear; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    curl -fsSL -o /tmp/cpalius.zip "https://com.net.tr/CPalius/packages/cpalius-${CPALIUS_VERSION}.zip"; \
    echo "${CPALIUS_SHA256}  /tmp/cpalius.zip" | sha256sum -c -; \
    unzip -q /tmp/cpalius.zip -d /usr/src; \
    rm /tmp/cpalius.zip; \
    test -f /usr/src/cpalius/public/index.php; \
    chown -R www-data:www-data /usr/src/cpalius

COPY php.ini /usr/local/etc/php/conf.d/cpalius.ini
COPY docker-entrypoint.sh /usr/local/bin/cpalius-entrypoint

RUN set -eux; \
    chmod +x /usr/local/bin/cpalius-entrypoint; \
    a2enmod rewrite headers; \
    sed -ri 's#/var/www/html#/var/www/html/public#g' /etc/apache2/sites-available/000-default.conf; \
    printf '<Directory /var/www/html/public>\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-enabled/cpalius.conf

VOLUME /var/www/html
EXPOSE 80

ENTRYPOINT ["cpalius-entrypoint"]
CMD ["apache2-foreground"]

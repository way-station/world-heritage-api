# Production image for Koyeb. Build from the repository root:
#   docker build -f environment/production/docker/Dockerfile .
# No configuration is baked in: every setting comes from runtime environment
# variables, and config:cache runs at container start (see entrypoint.sh).
FROM php:8.4-fpm-bookworm

# pdo_pgsql (#794) links against libpq5, which stays; libpq-dev is only for the build.
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx gettext-base unzip libpq5 libpq-dev \
 && docker-php-ext-install -j"$(nproc)" pdo_mysql pdo_pgsql opcache \
 && apt-get purge -y --auto-remove libpq-dev \
 && rm -rf /var/lib/apt/lists/*

# ext-opentelemetry (#636): build it with PIE, then remove the build tools.
COPY --from=ghcr.io/php/pie:bin /pie /usr/local/bin/pie
RUN apt-get update && apt-get install -y --no-install-recommends $PHPIZE_DEPS git \
 && pie install open-telemetry/ext-opentelemetry \
 && apt-get purge -y --auto-remove $PHPIZE_DEPS git \
 && rm -rf /var/lib/apt/lists/* /tmp/* /usr/local/bin/pie

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# nginx runs as www-data: let it write its config and logs, drop the root-only lines.
RUN chown -R www-data:www-data /etc/nginx/conf.d /var/log/nginx /var/lib/nginx \
 && sed -ri 's/^\s*(user|pid)\b/# &/g' /etc/nginx/nginx.conf \
 && rm -f /etc/nginx/sites-enabled/default

WORKDIR /var/www

# Dependencies first, so a code-only change reuses this layer.
COPY src/composer.json src/composer.lock ./
RUN composer install --no-dev --no-interaction --no-progress --prefer-dist \
    --no-scripts --no-autoloader

COPY src/ ./
RUN composer dump-autoload --no-dev --optimize --classmap-authoritative \
 && chown -R www-data:www-data storage bootstrap/cache \
 && rm /usr/bin/composer

COPY environment/nginx/app.common.conf /etc/nginx/app.common.conf
COPY environment/production/nginx/app.production.conf.tpl /etc/nginx/templates/default.conf.template
COPY environment/production/docker/php-production.ini /usr/local/etc/php/conf.d/zz-production.ini
COPY environment/production/docker/php-fpm.conf /usr/local/etc/php-fpm.d/zz-pool.conf
COPY --chmod=755 environment/production/docker/entrypoint.sh /entrypoint.sh

USER www-data
CMD ["/entrypoint.sh"]

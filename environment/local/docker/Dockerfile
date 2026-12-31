FROM php:8.4-fpm-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx gettext-base unzip libpq-dev \
 && docker-php-ext-install -j"$(nproc)" pdo_mysql pdo_pgsql \
 && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

RUN chown -R www-data:www-data /etc/nginx/conf.d /var/log/nginx /var/lib/nginx

RUN sed -ri 's/^\s*(user|pid)\b/# &/g' /etc/nginx/nginx.conf
RUN rm -f /etc/nginx/sites-enabled/default

WORKDIR /var/www

ENV COMPOSER_HOME=/var/www/.composer
ENV COMPOSER_CACHE_DIR=/var/www/.composer/cache
RUN mkdir -p /var/www/.composer && chown -R www-data:www-data /var/www/.composer

COPY environment/nginx/app.common.conf /etc/nginx/app.common.conf
COPY environment/local/nginx/app.local.conf.tpl /etc/nginx/templates/default.conf.template

COPY environment/local/docker/php-local.ini /usr/local/etc/php/conf.d/zz-local.ini
COPY environment/local/docker/php-fpm.conf /usr/local/etc/php-fpm.d/zz-pool.conf

COPY environment/local/docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER www-data
CMD ["/entrypoint.sh"]
#!/usr/bin/env bash
set -e

export PORT="${PORT}"
command -v envsubst >/dev/null 2>&1 || { echo "envsubst not found"; exit 1; }

envsubst '$PORT' < /etc/nginx/templates/default.conf.template > /etc/nginx/conf.d/default.conf

# Local development only: never leave a cached config behind.
# src/ is bind-mounted, so a cached config.php would make phpunit ignore
# .env.testing and run against the development database.
php artisan config:clear || true
php artisan route:clear  || true

php-fpm -D
nginx -t -g 'pid /tmp/nginx.pid;'
nginx -g 'pid /tmp/nginx.pid; daemon off;'

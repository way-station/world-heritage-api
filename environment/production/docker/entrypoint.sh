#!/usr/bin/env bash
set -e

: "${PORT:?PORT is not set}"
envsubst '$PORT' < /etc/nginx/templates/default.conf.template > /etc/nginx/conf.d/default.conf

# Cache the configuration from this container's environment variables.
# This runs at start, never at build time, so no setting ends up in the image.
php artisan config:cache
php artisan route:cache
php artisan view:cache

php-fpm -D
nginx -t -g 'pid /tmp/nginx.pid;'
exec nginx -g 'pid /tmp/nginx.pid; daemon off;'

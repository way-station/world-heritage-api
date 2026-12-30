server {
    listen ${PORT};
    server_name _;

    include /etc/nginx/app.common.conf;

    # Content-Security-Policy is set per environment, not in app.common.conf:
    # production serves no Vite dev server.
    add_header Content-Security-Policy "default-src 'self'; img-src 'self' data: https://laravel.com; font-src 'self' https://fonts.bunny.net; style-src 'self' 'unsafe-inline' https://fonts.bunny.net; script-src 'self'; connect-src 'self'; frame-ancestors 'self'" always;
}

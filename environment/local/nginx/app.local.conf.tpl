server {
    listen ${PORT};
    server_name _;

    include /etc/nginx/app.common.conf;

    # Content-Security-Policy is set per environment, not in app.common.conf:
    # local allows the Vite dev server on host.docker.internal:5173.
    add_header Content-Security-Policy "default-src 'self' http://host.docker.internal:5173; img-src 'self' data: https://laravel.com; font-src 'self' https://fonts.bunny.net; style-src 'self' 'unsafe-inline' https://fonts.bunny.net; script-src 'self' 'unsafe-inline' 'unsafe-eval' http://host.docker.internal:5173; connect-src 'self' ws://host.docker.internal:5173 http://host.docker.internal:5173; frame-ancestors 'self'" always;
}

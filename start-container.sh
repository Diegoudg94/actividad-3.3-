#!/bin/sh
set -eu

if [ -n "${RAILWAY_ENVIRONMENT:-}" ]; then
    APP_ENV=production
    APP_DEBUG=false
    DB_CONNECTION=sqlite
    DB_DATABASE=/data/database.sqlite
    CACHE_STORE=file
    CACHE_DRIVER=file
    SESSION_DRIVER=file
    QUEUE_CONNECTION=sync
    PORT="${PORT:-8080}"
    export APP_ENV APP_DEBUG DB_CONNECTION DB_DATABASE CACHE_STORE CACHE_DRIVER
    export SESSION_DRIVER QUEUE_CONNECTION PORT
    if [ -n "${DB_URL:-}" ]; then
        echo 'Se ignora DB_URL para utilizar /data/database.sqlite.' >&2
    fi
    unset DB_URL
    echo "APP_ENV=$APP_ENV DB_CONNECTION=$DB_CONNECTION DB_DATABASE=$DB_DATABASE PORT=$PORT"

    if [ ! -d /data ]; then
        echo 'Falta el directorio /data del volumen persistente.' >&2
        exit 1
    fi
    # Railway monta el volumen al iniciar el contenedor, no durante la compilación.
    if [ -r /proc/self/mountinfo ]; then
        if ! grep -Fq ' /data ' /proc/self/mountinfo; then
            echo 'El volumen persistente no está montado en /data.' >&2
            exit 1
        fi
    elif ! mountpoint -q /data; then
        echo 'El volumen persistente no está montado en /data.' >&2
        exit 1
    fi
    if [ ! -w /data ]; then
        echo 'El volumen /data no tiene permisos de escritura.' >&2
        exit 1
    fi
    for writable_dir in storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache; do
        if [ ! -d "$writable_dir" ] || [ ! -w "$writable_dir" ]; then
            echo "El directorio $writable_dir no existe o no tiene permisos de escritura." >&2
            exit 1
        fi
    done
else
    DB_CONNECTION="${DB_CONNECTION:-sqlite}"
    DB_DATABASE="${DB_DATABASE:-database/database.sqlite}"
    PORT="${PORT:-8080}"
    export DB_CONNECTION DB_DATABASE PORT
    echo "APP_ENV=${APP_ENV:-local} DB_CONNECTION=$DB_CONNECTION DB_DATABASE=$DB_DATABASE PORT=$PORT"
fi

if ! php -r 'exit(extension_loaded("pdo_sqlite") ? 0 : 1);'; then
    echo 'Falta la extensión PHP pdo_sqlite.' >&2
    exit 1
fi

if [ "$DB_CONNECTION" = sqlite ] && [ "$DB_DATABASE" != :memory: ] && [ ! -e "$DB_DATABASE" ]; then
    mkdir -p "$(dirname "$DB_DATABASE")"
    touch "$DB_DATABASE"
fi
if [ "$DB_CONNECTION" = sqlite ] && [ "$DB_DATABASE" != :memory: ] && { [ ! -f "$DB_DATABASE" ] || [ ! -w "$DB_DATABASE" ]; }; then
    echo "La base SQLite $DB_DATABASE no es un archivo con permisos de escritura." >&2
    exit 1
fi

php artisan config:clear
php artisan migrate --force

exec docker-php-entrypoint --config /Caddyfile --adapter caddyfile

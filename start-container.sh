#!/bin/sh
set -eu

# Railway monta el volumen al iniciar el contenedor; no está disponible durante el build.
if [ -n "${RAILWAY_ENVIRONMENT:-}" ]; then
    if [ -z "${RAILWAY_VOLUME_MOUNT_PATH:-}" ] || [ ! -d "$RAILWAY_VOLUME_MOUNT_PATH" ]; then
        echo 'Se requiere un volumen de Railway para conservar la base SQLite.' >&2
        exit 1
    fi

    export DB_CONNECTION=sqlite
    unset DB_URL
    export DB_DATABASE="${DB_DATABASE:-$RAILWAY_VOLUME_MOUNT_PATH/database.sqlite}"
    case "$DB_DATABASE" in
        "$RAILWAY_VOLUME_MOUNT_PATH"/*) ;;
        *) echo 'DB_DATABASE debe estar dentro del volumen de Railway.' >&2; exit 1 ;;
    esac
fi

export CACHE_STORE=file
export SESSION_DRIVER=file
export QUEUE_CONNECTION=sync

# El cache de configuración generado durante el build puede tener otros valores.
php artisan config:clear
php artisan optimize:clear

if [ "${DB_CONNECTION:-sqlite}" = sqlite ] && [ -n "${DB_DATABASE:-}" ] && [ ! -f "$DB_DATABASE" ]; then
    touch "$DB_DATABASE"
fi

php artisan migrate --force
php artisan optimize

exec docker-php-entrypoint --config /Caddyfile --adapter caddyfile

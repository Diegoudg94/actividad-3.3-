#!/bin/sh
set -eu

# El cache de compilación debe eliminarse antes de que Laravel lea la conexión.
php artisan config:clear

if ! php -r 'exit(extension_loaded("pdo_sqlite") ? 0 : 1);'; then
    echo 'Falta la extensión PHP pdo_sqlite.' >&2
    exit 1
fi

if [ -n "${RAILWAY_ENVIRONMENT:-}" ]; then
    if [ "${DB_CONNECTION:-sqlite}" != sqlite ]; then
        echo 'DB_CONNECTION debe ser sqlite en Railway.' >&2
        exit 1
    fi
    if [ -n "${DB_URL:-}" ]; then
        echo 'DB_URL debe estar vacío para utilizar DB_DATABASE con SQLite.' >&2
        exit 1
    fi
    if [ -z "${RAILWAY_VOLUME_MOUNT_PATH:-}" ] || [ ! -d "$RAILWAY_VOLUME_MOUNT_PATH" ]; then
        echo 'Falta el volumen persistente de Railway.' >&2
        exit 1
    fi
    if [ "${DB_DATABASE:-}" != "$RAILWAY_VOLUME_MOUNT_PATH/database.sqlite" ]; then
        echo 'DB_DATABASE debe apuntar a database.sqlite dentro del volumen de Railway.' >&2
        exit 1
    fi
    if [ "${CACHE_STORE:-file}" != file ] || [ "${SESSION_DRIVER:-file}" != file ]; then
        echo 'CACHE_STORE y SESSION_DRIVER deben ser file.' >&2
        exit 1
    fi
fi

if [ "${DB_CONNECTION:-sqlite}" = sqlite ]; then
    database_file="${DB_DATABASE:-database/database.sqlite}"
    if [ "$database_file" != :memory: ] && [ ! -f "$database_file" ]; then
        mkdir -p "$(dirname "$database_file")"
        touch "$database_file"
    fi
fi

php artisan migrate --force

exec docker-php-entrypoint --config /Caddyfile --adapter caddyfile

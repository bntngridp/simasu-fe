#!/bin/sh
set -eu

if [ "$1" = "apache2-foreground" ]; then
    : "${APP_KEY:?Set APP_KEY for Laravel}"
    if [ "${DB_CONNECTION:-sqlite}" = "sqlite" ]; then
        install -d -o www-data -g www-data "$(dirname "$DB_DATABASE")"
        gosu www-data touch "$DB_DATABASE"
    fi

    attempt=1
    until gosu www-data php artisan migrate --force --no-interaction; do
        if [ "$attempt" -ge 10 ]; then
            echo "Database migration failed after ${attempt} attempts." >&2
            exit 1
        fi
        attempt=$((attempt + 1))
        sleep 2
    done
fi

exec docker-php-entrypoint "$@"

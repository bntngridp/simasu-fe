#!/bin/sh
set -eu

if [ "$1" = "apache2-foreground" ]; then
    : "${APP_KEY:?Set APP_KEY for Laravel}"
    if [ "${DB_CONNECTION:-sqlite}" = "sqlite" ]; then
        install -d -o www-data -g www-data "$(dirname "$DB_DATABASE")"
        gosu www-data touch "$DB_DATABASE"
    fi

    gosu www-data php artisan migrate --force --no-interaction
fi

exec docker-php-entrypoint "$@"

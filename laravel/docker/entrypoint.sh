#!/bin/sh
set -eu

if [ -n "${APP_KEY_FILE:-}" ]; then
    APP_KEY="$(cat "$APP_KEY_FILE")"
    : "${APP_KEY:?Application key file is empty}"
    export APP_KEY
fi

if [ -n "${DB_PASSWORD_FILE:-}" ]; then
    DB_PASSWORD="$(cat "$DB_PASSWORD_FILE")"
    : "${DB_PASSWORD:?Database password file is empty}"
    export DB_PASSWORD
fi

if [ -n "${LARAVEL_STORAGE_PATH:-}" ]; then
    mkdir -p "$LARAVEL_STORAGE_PATH"/app/private "$LARAVEL_STORAGE_PATH"/app/public \
        "$LARAVEL_STORAGE_PATH"/framework/cache/data "$LARAVEL_STORAGE_PATH"/framework/sessions \
        "$LARAVEL_STORAGE_PATH"/framework/views "$LARAVEL_STORAGE_PATH"/logs
fi

if [ "${CACHE_LARAVEL_CONFIG:-0}" = 1 ]; then
    (umask 077; php artisan config:cache --no-ansi --quiet)
    chmod 600 "$APP_CONFIG_CACHE"
fi

exec docker-php-entrypoint "$@"

#!/bin/sh
set -eu

APP=/var/www/html

# First start: the volume is empty, so put the release files in it.
# Later starts keep what is there; CPalius updates itself from the admin panel.
if [ ! -e "$APP/public/index.php" ]; then
    echo "CPalius: copying release files into $APP"
    cp -a /usr/src/cpalius/. "$APP/"
    # The installer builds .env from .env.example; point it at the stack's services.
    if [ -n "${REDIS_URL:-}" ]; then
        sed -i "s#^REDIS_URL=.*#REDIS_URL=${REDIS_URL}#" "$APP/.env.example"
        sed -i "s#^CPALIUS_REDIS=.*#CPALIUS_REDIS=1#" "$APP/.env.example"
    fi
    if [ -n "${MEMCACHED_DSN:-}" ]; then
        sed -i "s#^MEMCACHED_DSN=.*#MEMCACHED_DSN=${MEMCACHED_DSN}#" "$APP/.env.example"
        sed -i "s#^CPALIUS_MEMCACHED=.*#CPALIUS_MEMCACHED=1#" "$APP/.env.example"
    fi
    chown -R www-data:www-data "$APP"
fi

# Scheduled tasks (publishing, cleanup). Runs once a minute after the install wizard has finished.
if [ "${CPALIUS_CRON:-1}" = "1" ]; then
    (
        while sleep 60; do
            if [ -f "$APP/.env" ] && [ ! -f "$APP/cp-core/var/installing.lock" ]; then
                su www-data -s /bin/sh -c "php $APP/cp-core/bin/console cp:cron:run --no-interaction" >/dev/null 2>&1 || true
            fi
        done
    ) &
fi

exec docker-php-entrypoint "$@"

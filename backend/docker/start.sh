#!/bin/sh
set -e
# Render's generateValue gives a base64 256-bit key without Laravel's prefix.
case "${APP_KEY:-}" in
  ''|base64:*) ;;
  *) export APP_KEY="base64:${APP_KEY}" ;;
esac
php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan migrate --force
php artisan storage:link 2>/dev/null || true
# Starter catalogue in the background so the health check is not blocked; resumes on the next boot if killed.
php artisan library:bootstrap &
exec php artisan serve --host=0.0.0.0 --port="${PORT:-8080}"

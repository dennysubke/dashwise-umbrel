#!/bin/sh
set -eu
: "${PB_ADMIN_EMAIL:?}" "${PB_ADMIN_PASSWORD:?}"
case "$1" in
 web) exec node node_modules/next/dist/bin/next start -H 0.0.0.0 -p 3000 ;;
 jobs) cd /app/jobs; exec npm start ;;
 db) cd /app/pocketbase
     pocketbase migrate up --dir=/app/pb_data --migrationsDir=/app/pocketbase/pb_migrations >/dev/null
     pocketbase superuser upsert "$PB_ADMIN_EMAIL" "$PB_ADMIN_PASSWORD" --dir=/app/pb_data >/dev/null
     unset PB_ADMIN_EMAIL PB_ADMIN_PASSWORD
     exec pocketbase serve --http=0.0.0.0:8090 --dir=/app/pb_data --migrationsDir=/app/pocketbase/pb_migrations ;;
 *) exit 2 ;;
esac

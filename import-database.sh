#!/bin/sh
# Imports base schemas, the DB 735.02 dumps and sql/updates into an empty MySQL service.
set -eu

dumps=${1:?usage: import-database.sh <directory with extracted DB 735.02 SQL files>}
dumps=$(cd "$dumps" && pwd)
cd "$(dirname "$0")"

for file in "$dumps/DB_world_735.02.sql" "$dumps/DB_hotfixes_735.02.sql"; do
    [ -f "$file" ] || { echo "Missing $file" >&2; exit 1; }
done

docker compose up -d --wait mysql

# The dumps and updates were written for MySQL 5.7 and fail in MySQL 8 strict mode.
mysql_run() {
    docker compose exec -T mysql sh -c \
        'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -u root --default-character-set=utf8mb4 --init-command="SET SESSION sql_mode=\"\"" "$@"' sh "$@"
}

tables=$(mysql_run -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema IN ('auth','characters','world','hotfixes','shop')")
if [ "$tables" != 0 ]; then
    echo "Databases are not empty; refusing to overwrite them." >&2
    exit 1
fi

for db in auth characters shop; do
    echo "Importing $db schema"
    mysql_run "$db" < "sql/base/${db}_database.sql"
done
for db in world hotfixes; do
    echo "Importing $db dump"
    mysql_run "$db" < "$dumps/DB_${db}_735.02.sql"
done

# Glob expansion is sorted, so dated update files apply in order.
export LC_ALL=C
for db in auth characters world hotfixes shop; do
    echo "Applying $db updates"
    for file in "sql/updates/$db"/*.sql; do
        mysql_run "$db" < "$file" || { echo "Failed: $file" >&2; exit 1; }
    done
done

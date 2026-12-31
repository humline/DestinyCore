#!/bin/sh
set -eu

server=${1:?expected server name}
shift
case "$server" in
    bnetserver|worldserver) ;;
    *) echo "Unknown server: $server" >&2; exit 1 ;;
esac
case "${MYSQL_PASSWORD:-}" in
    ''|*[!a-zA-Z0-9]*) echo "MYSQL_PASSWORD must be nonempty and contain only ASCII letters and digits" >&2; exit 1 ;;
esac

config="/opt/destiny/etc/$server.conf"
if [ -f "/config/$server.conf" ]; then
    cp "/config/$server.conf" "$config"
else
    cp "$config.dist" "$config"
fi

sed -i \
    -e "s|^LoginDatabaseInfo[[:space:]]*=.*|LoginDatabaseInfo = \"mysql;3306;destiny;$MYSQL_PASSWORD;auth\"|" \
    -e 's|^Updates.EnableDatabases[[:space:]]*=.*|Updates.EnableDatabases = 0|' \
    "$config"
if [ "$server" = worldserver ]; then
    sed -i \
        -e "s|^WorldDatabaseInfo[[:space:]]*=.*|WorldDatabaseInfo = \"mysql;3306;destiny;$MYSQL_PASSWORD;world\"|" \
        -e "s|^CharacterDatabaseInfo[[:space:]]*=.*|CharacterDatabaseInfo = \"mysql;3306;destiny;$MYSQL_PASSWORD;characters\"|" \
        -e "s|^HotfixDatabaseInfo[[:space:]]*=.*|HotfixDatabaseInfo = \"mysql;3306;destiny;$MYSQL_PASSWORD;hotfixes\"|" \
        -e "s|^ShopDatabaseInfo[[:space:]]*=.*|ShopDatabaseInfo = \"mysql;3306;destiny;$MYSQL_PASSWORD;shop\"|" \
        -e 's|^DataDir[[:space:]]*=.*|DataDir = "/data"|' \
        -e 's|^Console.Enable[[:space:]]*=.*|Console.Enable = 0|' \
        "$config"
fi
exec "./$server" "$@"

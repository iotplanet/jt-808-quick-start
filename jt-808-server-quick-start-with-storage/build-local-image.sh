#!/usr/bin/env sh
set -eu

if [ "$#" -ne 1 ] || { [ "$1" != blocking ] && [ "$1" != nonblocking ]; }; then
    echo "用法: $0 blocking|nonblocking" >&2
    exit 2
fi

cd "$(dirname "$0")"
(
    cd ../jt-808-server-quick-start-with-storage-ui
    pnpm install --frozen-lockfile
    pnpm build
)

mvn -f "../jt-808-server-quick-start-with-storage-$1/pom.xml" clean verify
docker compose -f compose.yaml -f compose.local.yaml build "server-$1"

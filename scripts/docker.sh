#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ ! -f .env ]; then
  (umask 077; secret=$(openssl rand -hex 18); printf 'POSTGRES_PASSWORD=%s\n' "$secret" >.env)
fi
dc() { docker compose -f docker-compose.yml "$@"; }
sql() { dc exec -T db psql -X -U postgres -v ON_ERROR_STOP=1 -d v.oya "$@"; }
case "$1" in
  db)
    dc up -d --wait --wait-timeout 120 db
    table_count=$(sql -Atc "SELECT count(*) FROM pg_tables WHERE schemaname='public'")
    if [ "$table_count" = 0 ]; then
      { echo 'BEGIN;'; cat db/schema.sql; sed -e '/^BEGIN;$/d' -e '/^COMMIT;$/d' db/seed.sql; cat db/indexes.sql; echo 'COMMIT;'; } | sql -q
    fi
    sql -q < db/check.sql
    ;;
  check)
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    for q in queries/*.sql; do
      id=$(basename "$q" | cut -c 1-2)
      sql -q --csv < "$q" > "$work/$id.csv"
      diff -u "results/rows/$id.csv" "$work/$id.csv"
      echo "OK $q"
    done
    ;;
  dump)
    dc exec -T db pg_dump -U postgres -d v.oya -E UTF8 --no-owner --no-privileges --clean --if-exists --create > v.oya.sql.tmp
    test -s v.oya.sql.tmp && mv v.oya.sql.tmp v.oya.sql
    ;;
  restore-test)
    # Изолированный временный контейнер без томов и опубликованных портов.
    name="voya-restore-$$"
    docker run -d --rm --name "$name" --network none -e POSTGRES_PASSWORD="$(openssl rand -hex 18)" postgres:18 >/dev/null
    trap 'docker stop "$name" >/dev/null 2>&1 || true' EXIT
    i=0
    until docker exec "$name" pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1; do
      i=$((i+1)); test "$i" -lt 90 || exit 1; sleep 1
    done
    restore_sql() { docker exec -i "$name" psql -Xq -U postgres -v ON_ERROR_STOP=1 "$@"; }
    restore_sql -d postgres < v.oya.sql
    restore_sql -d v.oya < db/check.sql
    for q in queries/*.sql; do
      id=$(basename "$q" | cut -c 1-2)
      got=$(restore_sql -d v.oya --csv < "$q")
      test "$got" = "$(cat "results/rows/$id.csv")" || { echo "Mismatch $q"; exit 1; }
      echo "Restore OK $q"
    done
    ;;
  explain)
    mkdir -p recheck
    for q in queries/*.sql; do
      id=$(basename "$q" | cut -c 1-2)
      { echo 'EXPLAIN (ANALYZE, BUFFERS)'; cat "$q"; } | sql -qAt >"recheck/$id.txt"
    done
    ;;
  stop) dc stop ;;
  config) dc config --quiet ;;
  *) exit 2 ;;
esac

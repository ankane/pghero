#!/bin/sh
set -eu

umask 077
password_file=/run/secrets/postgres_password
if [ ! -s "$password_file" ]; then
  echo 'Missing PostgreSQL password. Use ./docker/up.sh to start or ./docker/up.sh test to run tests.' >&2
  exit 1
fi

# libpq uses backslashes to escape colons and backslashes in password files.
password=$(sed 's/[\\:]/\\&/g' "$password_file")
PGPASSFILE=$(mktemp /run/pghero/pgpass.XXXXXXXX)
export PGPASSFILE
printf '%s:5432:*:%s:%s\n' "$PGHOST" "$PGUSER" "$password" > "$PGPASSFILE"
unset password
exec "$@"

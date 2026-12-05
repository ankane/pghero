#!/usr/bin/env bash
set +x
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
umask 077
password_file=.pghero-postgres-password.gpg
gpg_options=(--batch --pinentry-mode loopback --no-symkey-cache --passphrase-fd 3)
unset PGHERO_POSTGRES_SECRET passphrase confirmation

read_secret() {
  IFS= read -r -s -p "$1" "$2"
  printf '\n' >&2
}

if [[ -e "$password_file" ]]; then
  read_secret 'Unlock PostgreSQL password with your encryption passphrase: ' passphrase
  PGHERO_POSTGRES_SECRET=$(gpg "${gpg_options[@]}" --decrypt -- "$password_file" 3<<<"$passphrase")
else
  read_secret 'Choose a PostgreSQL password: ' PGHERO_POSTGRES_SECRET
  read_secret 'Confirm the PostgreSQL password: ' confirmation
  if [[ -z "$PGHERO_POSTGRES_SECRET" || "$PGHERO_POSTGRES_SECRET" != "$confirmation" ]]; then
    echo 'Enter a non-empty password that matches the confirmation.' >&2
    exit 1
  fi

  read_secret 'Choose a separate encryption passphrase: ' passphrase
  read_secret 'Confirm the encryption passphrase: ' confirmation
  if [[ -z "$passphrase" || "$passphrase" != "$confirmation" || "$passphrase" == "$PGHERO_POSTGRES_SECRET" ]]; then
    echo 'Enter a separate, non-empty passphrase that matches the confirmation.' >&2
    exit 1
  fi

  encrypted_tmp=$(mktemp "$password_file.XXXXXXXX")
  trap 'rm -f -- "$encrypted_tmp"' EXIT
  printf '%s' "$PGHERO_POSTGRES_SECRET" |
    gpg "${gpg_options[@]}" --symmetric --cipher-algo AES256 3<<<"$passphrase" > "$encrypted_tmp"
  ln -- "$encrypted_tmp" "$password_file"
  rm -- "$encrypted_tmp"
  trap - EXIT
fi

unset passphrase confirmation
if [[ -z "$PGHERO_POSTGRES_SECRET" ]]; then
  echo 'The encrypted PostgreSQL password is empty.' >&2
  exit 1
fi

export PGHERO_POSTGRES_SECRET
if [[ ${1:-} == sync-password ]]; then
  docker compose up -d --wait postgres
  printf '%s\n%s\n' "$PGHERO_POSTGRES_SECRET" "$PGHERO_POSTGRES_SECRET" |
    docker compose exec -T postgres psql -X -v ON_ERROR_STOP=1 -U pghero -d postgres -c '\password pghero'
  echo 'PostgreSQL now uses the saved password.'
  exit 0
fi

if [[ ${1:-} == test ]]; then
  shift
  exec docker compose run --build --rm test "$@"
fi

exec docker compose up --build -d "$@"

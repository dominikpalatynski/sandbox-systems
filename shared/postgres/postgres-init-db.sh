#!/usr/bin/env bash

set -Eeuo pipefail

# DATABASE_URL points at the database that should be provisioned. An optional
# admin URL can be supplied when the application connection cannot connect to
# the PostgreSQL maintenance database or create databases.
: "${DATABASE_URL:?DATABASE_URL must be set}"

POSTGRES_LOCAL="${POSTGRES_LOCAL:-true}"
POSTGRES_DATA_DIR="${POSTGRES_DATA_DIR:-${SANDBOX_STATE_DIR:-/var/lib/sandbox}/postgres}"
POSTGRES_SOCKET_DIR="${POSTGRES_SOCKET_DIR:-$POSTGRES_DATA_DIR}"
POSTGRES_HOST="${POSTGRES_HOST:-127.0.0.1}"
POSTGRES_PORT="${POSTGRES_PORT:-5432}"
POSTGRES_USER="${POSTGRES_USER:-postgres}"
POSTGRES_ADMIN_DATABASE="${POSTGRES_ADMIN_DATABASE:-postgres}"
POSTGRES_DB="${POSTGRES_DB:-}"

if [[ -z "$POSTGRES_DB" ]]; then
  database_url_without_query="${DATABASE_URL%%\?*}"
  POSTGRES_DB="${database_url_without_query##*/}"
fi
: "${POSTGRES_DB:?POSTGRES_DB must be set or included in DATABASE_URL}"

if ! psql_bin="$(command -v psql)"; then
  echo "PostgreSQL client (psql) is required but was not found in PATH." >&2
  exit 127
fi

resolve_command() {
  local candidate="$1"

  if [[ "$candidate" == */* ]]; then
    [[ -x "$candidate" ]] || return 1
    printf '%s' "$candidate"
    return 0
  fi

  command -v "$candidate"
}

temporary_server_started=false
postgres_ctl_bin=""

cleanup() {
  if [[ "$temporary_server_started" == true ]]; then
    "$postgres_ctl_bin" \
      -D "$POSTGRES_DATA_DIR" \
      -m fast \
      -w stop >/dev/null
  fi
}

trap cleanup EXIT

if [[ "$POSTGRES_LOCAL" == true ]]; then
  if ! initdb_bin="$(resolve_command "${POSTGRES_INITDB_BIN:-/usr/local/bin/postgres-initdb}")"; then
    echo "PostgreSQL initdb was not found." >&2
    exit 127
  fi

  if ! postgres_ctl_bin="$(resolve_command "${POSTGRES_PG_CTL_BIN:-/usr/local/bin/postgres-pg-ctl}")"; then
    echo "PostgreSQL pg_ctl was not found." >&2
    exit 127
  fi

  if [[ ! "$POSTGRES_PORT" =~ ^[0-9]+$ ]] || (( POSTGRES_PORT < 1 || POSTGRES_PORT > 65535 )); then
    echo "POSTGRES_PORT must be a valid TCP port." >&2
    exit 64
  fi

  if [[ ! "$POSTGRES_HOST" =~ ^[[:alnum:].:_-]+$ ]]; then
    echo "POSTGRES_HOST contains unsupported characters." >&2
    exit 64
  fi

  mkdir -p -- "$POSTGRES_DATA_DIR"
  mkdir -p -- "$POSTGRES_SOCKET_DIR"

  if [[ ! -f "$POSTGRES_DATA_DIR/PG_VERSION" ]]; then
    "$initdb_bin" \
      --auth-host=trust \
      --auth-local=trust \
      --username="$POSTGRES_USER" \
      --pgdata="$POSTGRES_DATA_DIR"
  fi

  if ! "$postgres_ctl_bin" -D "$POSTGRES_DATA_DIR" status >/dev/null 2>&1; then
    "$postgres_ctl_bin" \
      -D "$POSTGRES_DATA_DIR" \
      -l "$POSTGRES_DATA_DIR/postgres-init.log" \
      -o "-h ${POSTGRES_HOST} -p ${POSTGRES_PORT} -k ${POSTGRES_SOCKET_DIR}" \
      -w start
    temporary_server_started=true
  fi
fi

quote_identifier() {
  local identifier="$1"
  identifier="${identifier//\"/\"\"}"
  printf '"%s"' "$identifier"
}

quote_literal() {
  local literal="$1"
  literal="${literal//\'/\'\'}"
  printf "'%s'" "$literal"
}

# Replace the database part of DATABASE_URL while retaining credentials,
# host, port, and query parameters such as sslmode=require.
admin_url="${POSTGRES_ADMIN_URL:-}"
if [[ -z "$admin_url" ]]; then
  database_url_without_query="${DATABASE_URL%%\?*}"
  query_suffix=""

  if [[ "$DATABASE_URL" == *\?* ]]; then
    query_suffix="?${DATABASE_URL#*\?}"
  fi

  if [[ "$database_url_without_query" != */* ]]; then
    echo "DATABASE_URL must be a PostgreSQL URI with a database path." >&2
    exit 64
  fi

  admin_url="${database_url_without_query%/*}/${POSTGRES_ADMIN_DATABASE}${query_suffix}"
fi

if [[ "$POSTGRES_DB" == "$POSTGRES_ADMIN_DATABASE" ]]; then
  echo "PostgreSQL database already uses the admin database: ${POSTGRES_DB}"
  exit 0
fi

database_exists="$(
  database_literal="$(quote_literal "$POSTGRES_DB")"
  "$psql_bin" "$admin_url" \
    --no-psqlrc \
    -v ON_ERROR_STOP=1 \
    --tuples-only \
    --no-align \
    --command="SELECT 1 FROM pg_database WHERE datname = ${database_literal};"
)"

if [[ "$database_exists" =~ ^[[:space:]]*1[[:space:]]*$ ]]; then
  echo "PostgreSQL database already exists: ${POSTGRES_DB}"
  exit 0
fi

database_identifier="$(quote_identifier "$POSTGRES_DB")"
owner_identifier="$(quote_identifier "$POSTGRES_USER")"

"$psql_bin" "$admin_url" \
  --no-psqlrc \
  -v ON_ERROR_STOP=1 \
  --command="CREATE DATABASE ${database_identifier} OWNER ${owner_identifier};"

echo "Created PostgreSQL database: ${POSTGRES_DB}"

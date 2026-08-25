#!/usr/bin/env bash

set -Eeuo pipefail

export DATABASE_URL="${DATABASE_URL:?DATABASE_URL must be set}"

postgres_marker="${HOME}/.local/state/sandbox/postgres-init.done"
if [[ ! -f "$postgres_marker" ]]; then
  mkdir -p -- "$(dirname -- "$postgres_marker")"
  "${SANDBOX_ROOT}/postgres-init/postgres-init-db.sh"
  touch "$postgres_marker"
fi

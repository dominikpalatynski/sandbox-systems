#!/usr/bin/env bash

set -Eeuo pipefail

export DATABASE_URL="${DATABASE_URL:?DATABASE_URL must be set}"

postgres_marker="${POSTGRES_INIT_MARKER:-${SANDBOX_STATE_DIR}/postgres-init.done}"
if [[ ! -f "$postgres_marker" ]]; then
  mkdir -p -- "$(dirname -- "$postgres_marker")"
  "${SANDBOX_LIBEXEC_DIR}/postgres-init-db.sh"
  touch "$postgres_marker"
fi

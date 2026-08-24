#!/usr/bin/env bash

set -Eeuo pipefail

"${SANDBOX_LIBEXEC_DIR}/postgres-init.sh"
"${SANDBOX_LIBEXEC_DIR}/seed-src-code.sh"

exec pm2-runtime "${PROCESSES_FILE}"

#!/usr/bin/env bash

set -Eeuo pipefail

"${SANDBOX_ROOT}/postgres-init/postgres-init.sh"
"${SANDBOX_ROOT}/seed-src-code/seed-src-code.sh"

exec "${SANDBOX_ROOT}/pm2/bin/pm2-runtime" "${SANDBOX_ROOT}/ecosystem.config.cjs"

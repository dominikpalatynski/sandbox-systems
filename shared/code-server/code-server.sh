#!/usr/bin/env bash

set -Eeuo pipefail

exec "${SANDBOX_ROOT}/code-server/bin/code-server" \
  --bind-addr "${BIND_ADDR}" \
  --auth none \
  --user-data-dir "${USER_DATA_DIR}" \
  --disable-telemetry \
  --disable-update-check \
  --disable-getting-started-override \
  --disable-workspace-trust \
  --app-name sandbox-systems-app \
  --welcome-text 'sandbox-systems Editor' \
  "${PROJECT_DIR}"

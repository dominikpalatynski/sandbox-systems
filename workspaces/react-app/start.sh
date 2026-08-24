#!/usr/bin/env bash

set -Eeuo pipefail

if [[ ! -f "${WORKSPACE_PATH}/package.json" ]]; then
  if [[ ! -f "${WORKSPACE_SEED_DIR}/package.json" ]]; then
    echo "React workspace seed is missing: ${WORKSPACE_SEED_DIR}/package.json" >&2
    exit 1
  fi

  cp -a "${WORKSPACE_SEED_DIR}/." "${WORKSPACE_PATH}/"
fi

exec pm2-runtime "${PROCESSES_FILE}"

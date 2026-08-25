#!/usr/bin/env bash

set -Eeuo pipefail

seed_dir="${SANDBOX_ROOT}/seeds/react-app"

if [[ ! -f "${PROJECT_DIR}/package.json" ]]; then
  if [[ ! -f "${seed_dir}/package.json" ]]; then
    echo "React workspace seed is missing: ${seed_dir}/package.json" >&2
    exit 1
  fi

  cp -a "${seed_dir}/." "${PROJECT_DIR}/"
fi

#!/usr/bin/env bash

set -Eeuo pipefail

usage() {
  cat >&2 <<'EOF'
Usage:
  start-snapshot.sh <snapshot-name> <sandbox-name> [daytona-options...]

Example:
  start-snapshot.sh \
    sandbox-systems-react-v1 \
    sandbox-systems-test-1
EOF
}

if [[ $# -lt 2 ]]; then
  usage
  exit 64
fi

snapshot_name=$1
sandbox_name=$2
shift 2

if ! command -v daytona >/dev/null 2>&1; then
  echo "Error: daytona CLI was not found in PATH." >&2
  exit 127
fi

exec daytona create \
  --name "$sandbox_name" \
  --snapshot "$snapshot_name" \
  "$@"

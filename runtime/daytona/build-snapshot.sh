#!/usr/bin/env bash

set -Eeuo pipefail

usage() {
  cat >&2 <<'EOF'
Usage:
  build-snapshot.sh <snapshot-name> <dockerfile> <context-directory> [daytona-options...]

Example:
  build-snapshot.sh \
    sandbox-systems-react-v1 \
    workspaces/react-app/Dockerfile \
    .
EOF
}

if [[ $# -lt 3 ]]; then
  usage
  exit 64
fi

snapshot_name=$1
dockerfile=$2
context_directory=$3
shift 3

if ! command -v daytona >/dev/null 2>&1; then
  echo "Error: daytona CLI was not found in PATH." >&2
  exit 127
fi

if [[ ! -f "$dockerfile" ]]; then
  echo "Error: Dockerfile does not exist: $dockerfile" >&2
  exit 66
fi

if [[ ! -d "$context_directory" ]]; then
  echo "Error: build context directory does not exist: $context_directory" >&2
  exit 66
fi

dockerfile="$(cd -- "$(dirname -- "$dockerfile")" && pwd)/$(basename -- "$dockerfile")"
context_directory="$(cd -- "$context_directory" && pwd)"

exec daytona snapshot create "$snapshot_name" \
  --dockerfile "$dockerfile" \
  --context "$context_directory" \
  --sandbox-class container \
  "$@"

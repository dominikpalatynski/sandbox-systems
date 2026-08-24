#!/usr/bin/env bash

set -Eeuo pipefail

workspace_path="${WORKSPACE_PATH:?WORKSPACE_PATH must be set}"
seed_dir="${WORKSPACE_SEED_DIR:?WORKSPACE_SEED_DIR must be set}"

if [[ ! -f "${workspace_path}/package.json" ]]; then
  if [[ ! -f "${seed_dir}/package.json" ]]; then
    echo "Open Mercato workspace seed is missing: ${seed_dir}/package.json" >&2
    exit 1
  fi

  cp -a "${seed_dir}/." "${workspace_path}/"
fi

postgres_local="${POSTGRES_LOCAL:-true}"
postgres_data_dir="${POSTGRES_DATA_DIR:-${SANDBOX_STATE_DIR:-/var/lib/sandbox}/postgres}"
postgres_socket_dir="${POSTGRES_SOCKET_DIR:-${postgres_data_dir}}"
postgres_host="${POSTGRES_HOST:-127.0.0.1}"
postgres_port="${POSTGRES_PORT:-5432}"
postgres_ctl_bin="${POSTGRES_PG_CTL_BIN:-/usr/local/bin/postgres-pg-ctl}"
database_url="${DATABASE_URL:?DATABASE_URL must be set}"

if ! command -v psql >/dev/null 2>&1; then
  echo "PostgreSQL client (psql) is required but was not found in PATH." >&2
  exit 127
fi

postgres_started_by_seed=false

stop_temporary_postgres() {
  if [[ "${postgres_started_by_seed}" == true ]]; then
    "${postgres_ctl_bin}" \
      -D "${postgres_data_dir}" \
      -m fast \
      -w stop >/dev/null
  fi
}

trap stop_temporary_postgres EXIT

if [[ "${postgres_local}" == true ]]; then
  if [[ ! -x "${postgres_ctl_bin}" ]]; then
    echo "PostgreSQL pg_ctl was not found: ${postgres_ctl_bin}" >&2
    exit 127
  fi

  if ! "${postgres_ctl_bin}" -D "${postgres_data_dir}" status >/dev/null 2>&1; then
    mkdir -p -- "${postgres_data_dir}" "${postgres_socket_dir}"
    "${postgres_ctl_bin}" \
      -D "${postgres_data_dir}" \
      -l "${postgres_data_dir}/postgres-preseed.log" \
      -o "-h ${postgres_host} -p ${postgres_port} -k ${postgres_socket_dir}" \
      -w start
    postgres_started_by_seed=true
  fi
fi

if ! migration_table_exists="$(
  psql "${database_url}" \
    --no-psqlrc \
    -v ON_ERROR_STOP=1 \
    --tuples-only \
    --no-align \
    --command="SELECT EXISTS (\
      SELECT 1\
      FROM information_schema.tables\
      WHERE table_schema = current_schema()\
        AND table_name = 'mikro_orm_migrations'\
    );"
)"; then
  echo "Could not inspect Open Mercato migration state." >&2
  exit 1
fi

if [[ "${migration_table_exists}" == "t" ]]; then
  if ! migration_completed="$(
    psql "${database_url}" \
      --no-psqlrc \
      -v ON_ERROR_STOP=1 \
      --tuples-only \
      --no-align \
      --command="SELECT EXISTS (SELECT 1 FROM mikro_orm_migrations);"
  )"; then
    echo "Could not inspect Open Mercato migration history." >&2
    exit 1
  fi
else
  migration_completed="f"
fi

if [[ "${migration_completed}" == "t" ]]; then
  echo "Open Mercato initial migration is already complete; skipping initialization."
  exit 0
fi

echo "Open Mercato initial migration is missing; initializing the database."
(
  cd "${workspace_path}"
  yarn initialize
)

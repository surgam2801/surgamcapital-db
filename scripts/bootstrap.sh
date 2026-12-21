#!/usr/bin/env bash
# Creates the Surgam database and its users on a fresh Postgres server (local, on-prem or RDS).
#
#   ADMIN_URL=postgres://<admin>@<host>:5432/postgres scripts/bootstrap.sh
#
# Passwords come from SURGAM_OWNER_PASSWORD, SURGAM_APP_PASSWORD and SURGAM_READONLY_PASSWORD,
# or are asked for. For RDS, add ?sslmode=verify-full&sslrootcert=<global-bundle.pem> to ADMIN_URL.
set -euo pipefail
cd "$(dirname "$0")/.."

: "${ADMIN_URL:?Set ADMIN_URL to the admin connection, for example postgres://postgres@localhost:5432/postgres}"
DB_NAME="${DB_NAME:-surgamcapital}"

ask() {
  local var="$1" label="$2"
  if [ -z "${!var:-}" ]; then
    read -rsp "Password for $label: " "$var"; echo
  fi
  local value="${!var}"
  if [ "${#value}" -lt 16 ]; then
    echo "The $label password must be at least 16 characters." >&2; exit 1
  fi
}
ask SURGAM_OWNER_PASSWORD surgam_owner
ask SURGAM_APP_PASSWORD surgam_app
ask SURGAM_READONLY_PASSWORD surgam_readonly

psql "$ADMIN_URL" -X -q \
  -v dbname="$DB_NAME" \
  -v owner_password="$SURGAM_OWNER_PASSWORD" \
  -v app_password="$SURGAM_APP_PASSWORD" \
  -v readonly_password="$SURGAM_READONLY_PASSWORD" \
  -f sql/01-roles.sql

echo "Database $DB_NAME is ready. Next: run postgres/create_tables.sql as surgam_owner, then scripts/after-migrate.sh."

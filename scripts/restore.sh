#!/usr/bin/env bash
# Restores a backup from scripts/backup.sh into an EMPTY database (never over a live one).
#
#   TARGET_URL=postgres://surgam_owner:<password>@<host>:5432/surgamcapital_restore scripts/restore.sh backups/<file>.dump
#
# Then run scripts/after-migrate.sh against the target so the users get their rights.
set -euo pipefail
cd "$(dirname "$0")/.."
file="${1:?Give the backup file}"
: "${TARGET_URL:?Set TARGET_URL to an empty database, owned by surgam_owner}"

tables=$(psql "$TARGET_URL" -X -At -c "select count(*) from information_schema.tables where table_schema = 'public'")
if [ "$tables" != "0" ]; then
  echo "The target database already has $tables tables. Restore only into an empty database." >&2
  exit 1
fi
# Extensions are the server admin's job (sql/01-roles.sql), so they are left out of the restore.
list=$(mktemp)
trap 'rm -f "$list"' EXIT
pg_restore --list "$file" | grep -v -E ' (EXTENSION|COMMENT - EXTENSION) ' > "$list"
pg_restore --dbname="$TARGET_URL" --use-list="$list" --no-owner --no-privileges --exit-on-error --single-transaction "$file"
echo "Restored $file. Now run scripts/after-migrate.sh with OWNER_URL set to the target."

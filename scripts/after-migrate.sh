#!/usr/bin/env bash
# Re-applies the users' rights after the tables are created or changed. Safe to run any number of times.
#
#   OWNER_URL=postgres://surgam_owner:<password>@<host>:5432/surgamcapital scripts/after-migrate.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${OWNER_URL:?Set OWNER_URL to the surgam_owner connection for the surgamcapital database}"
psql "$OWNER_URL" -X -q -f sql/02-after-migrate.sql
echo "Rights are up to date."

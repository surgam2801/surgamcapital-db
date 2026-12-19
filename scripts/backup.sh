#!/usr/bin/env bash
# Writes a compressed logical backup (pg_dump custom format) to backups/.
# On RDS, automated backups and snapshots are the main protection; use this for an extra copy,
# before risky migrations, or to move data between servers. Backups hold personal data: keep them
# encrypted and in India.
#
#   DATABASE_URL=postgres://surgam_readonly:<password>@<host>:5432/surgamcapital scripts/backup.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${DATABASE_URL:?Set DATABASE_URL to the database to back up}"
mkdir -p backups
chmod 700 backups
file="backups/surgamcapital-$(date -u +%Y%m%dT%H%M%SZ).dump"
trap 'rm -f "$file"; echo "Backup failed; nothing kept." >&2' ERR
pg_dump "$DATABASE_URL" --exclude-schema=monitoring --format=custom --compress=9 --no-owner --no-privileges --file="$file"
chmod 600 "$file"
pg_restore --list "$file" > /dev/null   # fails if the file is unreadable
echo "Backup written: $file ($(du -h "$file" | cut -f1))"

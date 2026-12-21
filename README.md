# Surgam Capital database (PostgreSQL)

How Surgam's PostgreSQL database is set up, secured, backed up and hosted.

**The tables live here, in `postgres/`, and nowhere else.** The API (`surgamcapital-api`) reads these files: it builds
its development and test databases from them, and does not serve `/api/v1` on a database that does not match its code. The
mobile app only talks to the API.

| Path | What it is |
| --- | --- |
| `postgres/` | Every table, its definitions, names and sample data. Start with [postgres/README.md](postgres/README.md) |
| `postgres/create_tables.sql` | The one list of table files, in order. Add each new migration to it |
| `sql/01-roles.sql` | Creates the database and three users: `surgam_owner` (creates and changes tables), `surgam_app` (the API), `surgam_readonly` (reports) |
| `sql/02-after-migrate.sql` | Gives the users their rights on new tables; keeps `txn`, `aud_evnt` and the `_hist` tables append-only for the API |
| `scripts/bootstrap.sh` | Runs `01-roles.sql` with passwords from the environment or a prompt |
| `scripts/after-migrate.sh` | Runs `02-after-migrate.sql`; run after creating or changing tables |
| `scripts/backup.sh`, `scripts/restore.sh` | Logical backup (`pg_dump`) and restore into an empty database |
| `docs/aws-rds.md` | The plan for AWS RDS in Mumbai: sizes, settings, first-time setup, restore drill |

Needs the PostgreSQL client tools (`psql`, `pg_dump`, `pg_restore`), version 18 or later for an 18 server.

## Local development

See [postgres/README.md](postgres/README.md) to create `surgam_dev` with sample data. The API needs this repository
next to its own folder (or `DB_REPO_DIR`).

To try the production users locally:

```bash
ADMIN_URL=postgres://postgres@localhost:5432/postgres DB_NAME=surgam_local scripts/bootstrap.sh
psql postgres://surgam_owner@localhost:5432/surgam_local -X -q -f postgres/create_tables.sql
OWNER_URL=postgres://surgam_owner@localhost:5432/surgam_local scripts/after-migrate.sh
# optional: psql postgres://surgam_owner@localhost:5432/surgam_local -X -q -f postgres/sample_data/load_sample_data.sql
# then run the API with DATABASE_URL=postgres://surgam_app@localhost:5432/surgam_local
```

## Order on a new server

1. `scripts/bootstrap.sh` as the admin user
2. `postgres/create_tables.sql` as `surgam_owner` (its first file stands in for the mobile backend's tables; see "Known limits" in `postgres/README.md`)
3. `scripts/after-migrate.sh` as `surgam_owner`
4. Start the API as `surgam_app`

To change tables later: run only the new migration file as `surgam_owner`, then step 3, then deploy the API.

## Rules

- No passwords, connection strings with passwords, or backups in this repository (it is public).
- Backups contain personal and financial data: keep them encrypted, in India, and delete local copies after use.
- Never restore over a live database; restore into a new one and switch over.

# Surgam Capital database (PostgreSQL)

How Surgam's PostgreSQL database is set up, secured, backed up and hosted.

**The tables themselves live in `surgamcapital-api`** (`drizzle/schema.ts` and `drizzle/migrations/`),
next to the code that uses them, so the two never drift apart. This repository used to hold a second,
older MySQL copy of the schema; it was removed when the project moved to PostgreSQL.

| Path | What it is |
| --- | --- |
| `sql/01-roles.sql` | Creates the database and three users: `surgam_owner` (migrations), `surgam_app` (the API), `surgam_readonly` (reports) |
| `sql/02-after-migrate.sql` | Gives the users their rights on new tables; keeps `transactions` and `immutable_audit_logs` append-only for the API |
| `scripts/bootstrap.sh` | Runs `01-roles.sql` with passwords from the environment or a prompt |
| `scripts/after-migrate.sh` | Runs `02-after-migrate.sql`; run after every migration |
| `scripts/backup.sh`, `scripts/restore.sh` | Logical backup (`pg_dump`) and restore into an empty database |
| `docs/aws-rds.md` | The plan for AWS RDS in Mumbai: sizes, settings, first-time setup, restore drill |

Needs the PostgreSQL client tools (`psql`, `pg_dump`, `pg_restore`), version 18 or later for an 18 server.

## Local development

You don't need this repository to work on the API: it runs on PGlite, or on the Postgres container in
its own `docker-compose.yml`. Use this one to try the production users locally:

```bash
# in surgamcapital-api: npm run db:up   (Postgres 18 on localhost:5432, admin user "surgam")
ADMIN_URL=postgres://surgam:surgam@localhost:5432/postgres DB_NAME=surgam_local scripts/bootstrap.sh
# in surgamcapital-api, as the owner:
DATABASE_URL=postgres://surgam_owner:<owner password>@localhost:5432/surgam_local npm run build && npm run migrate:prod
OWNER_URL=postgres://surgam_owner:<owner password>@localhost:5432/surgam_local scripts/after-migrate.sh
# then run the API with DATABASE_URL=postgres://surgam_app:<app password>@localhost:5432/surgam_local
```

## Order on a new server

1. `scripts/bootstrap.sh` as the admin user
2. `npm run migrate:prod` in the API as `surgam_owner`
3. `scripts/after-migrate.sh` as `surgam_owner`
4. Start the API as `surgam_app`

## Rules

- No passwords, connection strings with passwords, or backups in this repository (it is public).
- Backups contain personal and financial data: keep them encrypted, in India, and delete local copies after use.
- Never restore over a live database; restore into a new one and switch over.

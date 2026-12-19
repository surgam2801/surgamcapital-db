-- Run after every `npm run migrate:prod` (scripts/after-migrate.sh does it). Safe to repeat.
-- Covers tables created before the default privileges existed, and keeps the
-- append-only tables append-only for the API user.
\set ON_ERROR_STOP on

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO surgam_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO surgam_app;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO surgam_readonly;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO surgam_readonly;

-- The migrations journal, so backups taken as surgam_readonly include it.
DO $$
BEGIN
  IF to_regnamespace('drizzle') IS NOT NULL THEN
    GRANT USAGE ON SCHEMA drizzle TO surgam_readonly;
    GRANT SELECT ON ALL TABLES IN SCHEMA drizzle TO surgam_readonly;
    GRANT SELECT ON ALL SEQUENCES IN SCHEMA drizzle TO surgam_readonly;
  END IF;
END $$;

-- Units confirmed by the exchange and the audit trail are never changed or removed by the app.
DO $$
BEGIN
  IF to_regclass('public.transactions') IS NOT NULL THEN
    REVOKE UPDATE, DELETE, TRUNCATE ON public.transactions FROM surgam_app;
  END IF;
  IF to_regclass('public.immutable_audit_logs') IS NOT NULL THEN
    REVOKE UPDATE, DELETE, TRUNCATE ON public.immutable_audit_logs FROM surgam_app;
  END IF;
END $$;

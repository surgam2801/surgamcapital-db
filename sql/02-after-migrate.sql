-- Run after creating the tables and after every migration (scripts/after-migrate.sh does it). Safe to repeat.
-- Covers tables created before the default privileges existed, and keeps the
-- append-only tables append-only for the API user.
\set ON_ERROR_STOP on

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO surgam_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO surgam_app;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO surgam_readonly;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO surgam_readonly;

-- Units confirmed by the exchange (txn), the audit trail (aud_evnt) and old versions of rows (the
-- _hist tables, which triggers fill) are never changed or removed by the app.
DO $$
DECLARE t text;
BEGIN
  FOR t IN SELECT tablename FROM pg_tables
           WHERE schemaname = 'public' AND (tablename IN ('txn', 'aud_evnt') OR tablename LIKE '%\_hist')
  LOOP
    EXECUTE format('REVOKE UPDATE, DELETE, TRUNCATE ON public.%I FROM surgam_app', t);
  END LOOP;
END $$;

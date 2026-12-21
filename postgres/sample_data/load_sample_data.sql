-- Loads sample data into an empty surgam_dev, after setup_local.sql has created the tables:
--   psql -h localhost -U postgres -d surgam_dev -f postgres/sample_data/load_sample_data.sql
-- All or nothing: it runs in one transaction and stops at the first error.
-- Files 01 to 05 are fictional: people, PANs, bank accounts, fund houses, schemes and NAVs. They use IDs below 1000.
-- Files 06 to 11 are the mock data that the API used to make for itself. They use IDs from 1001. The people and
-- all figures are made up too, but the fund houses and scheme names are real. Development only: these users have
-- a known password.
-- Once loaded, rebuild_local.sql refuses to run because the tables contain data.
\set ON_ERROR_STOP on
-- The files are UTF-8 (they contain Hindi text). Windows psql would otherwise read them as WIN1252.
\encoding UTF8

BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM usr) OR EXISTS (SELECT 1 FROM mtl_fnd_schm) THEN
        RAISE EXCEPTION 'Nothing was loaded: the tables already contain data.';
    END IF;
END $$;

-- Rows loaded here are marked as created by SAMPLE_DATA, and so are the history rows that
-- the updates in 05 cause.
SELECT set_config('app.usr_id', 'SAMPLE_DATA', true) AS loaded_by \gset

DO $$
DECLARE t text;
BEGIN
    FOR t IN SELECT table_name FROM information_schema.columns
             WHERE table_schema = 'public' AND column_name = 'cre_usr_id' AND table_name NOT LIKE '%\_hist' ESCAPE '\'
    LOOP
        EXECUTE format('ALTER TABLE %I ALTER COLUMN cre_usr_id SET DEFAULT %L', t, 'SAMPLE_DATA');
    END LOOP;
END $$;

\ir 01_reference_data.sql
\ir 02_users_and_partners.sql
\ir 03_kyc_bank_and_mandates.sql
\ir 04_goals_and_support.sql
\ir 05_folios_orders_and_holdings.sql
\ir 06_api_fund_catalogue.sql
\ir 07_api_index_values.sql
\ir 08_api_risk_rules.sql
\ir 09_api_users_and_kyc.sql
\ir 10_api_goals_and_support.sql
\ir 11_api_orders_and_holdings.sql

DO $$
DECLARE t text;
BEGIN
    FOR t IN SELECT table_name FROM information_schema.columns
             WHERE table_schema = 'public' AND column_name = 'cre_usr_id' AND table_name NOT LIKE '%\_hist' ESCAPE '\'
    LOOP
        EXECUTE format('ALTER TABLE %I ALTER COLUMN cre_usr_id DROP DEFAULT', t);
    END LOOP;
END $$;

-- The rows above use fixed IDs, so move each ID counter past the highest one used.
DO $$
DECLARE r record; mx bigint;
BEGIN
    FOR r IN SELECT c.relname AS tbl, a.attname AS col
             FROM pg_attribute a JOIN pg_class c ON c.oid = a.attrelid
             WHERE c.relnamespace = 'public'::regnamespace AND c.relkind = 'r' AND a.attidentity <> ''
    LOOP
        EXECUTE format('SELECT max(%I) FROM %I', r.col, r.tbl) INTO mx;
        IF mx IS NOT NULL THEN
            PERFORM setval(pg_get_serial_sequence(quote_ident(r.tbl), r.col), mx);
        END IF;
    END LOOP;
END $$;

COMMIT;

SELECT count(*) FILTER (WHERE n > 0) AS tables_with_sample_data,
       sum(n) AS sample_rows
FROM (
    SELECT (xpath('/row/n/text()', query_to_xml(format('SELECT count(*) AS n FROM %I', table_name), false, true, '')))[1]::text::bigint AS n
    FROM information_schema.tables
    WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
) t;

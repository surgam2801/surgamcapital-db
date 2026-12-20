-- Creates database surgam_dev and all 71 tables. Run once with psql:
--   psql -h localhost -U postgres -d postgres -f postgres/setup_local.sql
-- Stops at the first error. The tables are created in one transaction (all or nothing).
\set ON_ERROR_STOP on
-- Read the files as UTF-8 whatever the Windows code page, in case any text is not plain ASCII.
\encoding UTF8

CREATE DATABASE surgam_dev ENCODING 'UTF8' TEMPLATE template0;
\connect surgam_dev

BEGIN;
\ir local_baseline/V1_to_V4_stand_in.sql
\ir migration/V5__research_and_partners.sql
\ir migration/V6__investors_family_goals_support.sql
\ir migration/V7__kyc_and_payment_setup.sql
\ir migration/V8__orders_and_sips.sql
\ir migration/V9__portfolio_and_reports.sql
\ir migration/V10__history.sql
\ir migration/V11__definitions.sql
COMMIT;

SELECT count(*) AS tables_created
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

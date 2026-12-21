-- Creates all tables in the database you are connected to, which must be empty.
-- This is the one list of table files: setup_local.sql runs it, and so does the API (surgamcapital-api)
-- when it makes a new development or test database. Add each new migration at the end of the list.
--   psql <connection> -X -q -f postgres/create_tables.sql
-- All or nothing: it runs in one transaction and stops at the first error.
\set ON_ERROR_STOP on
\encoding UTF8

BEGIN;
\ir local_baseline/V1_to_V4_stand_in.sql
\ir migration/V5__research_and_partners.sql
\ir migration/V6__investors_family_goals_support.sql
\ir migration/V7__kyc_and_payment_setup.sql
\ir migration/V8__orders_and_sips.sql
\ir migration/V9__portfolio_and_reports.sql
\ir migration/V10__history.sql
\ir migration/V11__definitions.sql
\ir migration/V12__api_tables.sql
\ir migration/V13__api_columns.sql
COMMIT;

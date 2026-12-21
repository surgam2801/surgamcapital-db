-- Creates database surgam_dev and all 95 tables. Run once with psql:
--   psql -h localhost -U postgres -d postgres -f postgres/setup_local.sql
-- Stops at the first error. The tables are created in one transaction (all or nothing).
\set ON_ERROR_STOP on
-- Read the files as UTF-8 whatever the Windows code page, in case any text is not plain ASCII.
\encoding UTF8

CREATE DATABASE surgam_dev ENCODING 'UTF8' TEMPLATE template0;
\connect surgam_dev

\ir create_tables.sql

SELECT count(*) AS tables_created
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

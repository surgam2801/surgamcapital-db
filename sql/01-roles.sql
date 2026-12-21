-- Creates the Surgam database and its three users. Run once per server, as the admin user
-- (the RDS master user, or postgres locally), through scripts/bootstrap.sh, which passes the
-- passwords as psql variables so they never sit in a file:
--
--   surgam_owner     owns the tables; only the files that create or change tables use it
--   surgam_app       the API: reads and writes rows, cannot create, change or drop tables
--   surgam_readonly  reports and support look-ups: read only
\set ON_ERROR_STOP on

SELECT format('CREATE ROLE surgam_owner LOGIN PASSWORD %L', :'owner_password')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'surgam_owner') \gexec
SELECT format('CREATE ROLE surgam_app LOGIN PASSWORD %L', :'app_password')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'surgam_app') \gexec
SELECT format('CREATE ROLE surgam_readonly LOGIN PASSWORD %L', :'readonly_password')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'surgam_readonly') \gexec

-- On RDS the master user is not a superuser: it must be a member of a role to make it a database owner.
GRANT surgam_owner TO CURRENT_USER;

SELECT format('CREATE DATABASE %I OWNER surgam_owner ENCODING ''UTF8'' TEMPLATE template0', :'dbname')
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = :'dbname') \gexec

-- Safety limits for the API's sessions.
ALTER ROLE surgam_app SET statement_timeout = '30s';
ALTER ROLE surgam_app SET idle_in_transaction_session_timeout = '60s';
ALTER ROLE surgam_app SET lock_timeout = '10s';
ALTER ROLE surgam_readonly SET default_transaction_read_only = on;
ALTER ROLE surgam_readonly SET statement_timeout = '120s';
ALTER ROLE surgam_owner SET lock_timeout = '30s';

\connect :dbname

REVOKE ALL ON DATABASE :"dbname" FROM PUBLIC;
GRANT CONNECT, TEMPORARY ON DATABASE :"dbname" TO surgam_app;
GRANT CONNECT ON DATABASE :"dbname" TO surgam_readonly;

ALTER SCHEMA public OWNER TO surgam_owner;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO surgam_app, surgam_readonly;

-- Tables the migrations create later get the same rights.
ALTER DEFAULT PRIVILEGES FOR ROLE surgam_owner IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO surgam_app;
ALTER DEFAULT PRIVILEGES FOR ROLE surgam_owner IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO surgam_app;
ALTER DEFAULT PRIVILEGES FOR ROLE surgam_owner IN SCHEMA public GRANT SELECT ON TABLES TO surgam_readonly;
ALTER DEFAULT PRIVILEGES FOR ROLE surgam_owner IN SCHEMA public GRANT SELECT ON SEQUENCES TO surgam_readonly;

-- Statement statistics for tuning, kept out of the app's schema (RDS preloads the library).
CREATE SCHEMA IF NOT EXISTS monitoring;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements SCHEMA monitoring;
GRANT USAGE ON SCHEMA monitoring TO surgam_readonly;
GRANT pg_read_all_stats TO surgam_readonly;

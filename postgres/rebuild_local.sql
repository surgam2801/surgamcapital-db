-- Deletes the local surgam_dev database and creates it again from the current files.
-- Stops without changing anything if any table in surgam_dev contains a row.
-- Disconnects pgAdmin from surgam_dev; save any open queries first. Local use only:
--   psql -h localhost -U postgres -d postgres -f postgres/rebuild_local.sql
\set ON_ERROR_STOP on

\connect surgam_dev
DO $$
DECLARE
    t        record;
    has_rows boolean;
    found_in text := '';
BEGIN
    FOR t IN
        SELECT schemaname, tablename FROM pg_tables
        WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
    LOOP
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I.%I)', t.schemaname, t.tablename) INTO has_rows;
        IF has_rows THEN
            found_in := found_in || ' ' || t.tablename;
        END IF;
    END LOOP;
    IF found_in <> '' THEN
        RAISE EXCEPTION 'Nothing was changed. These tables contain data:%', found_in;
    END IF;
END;
$$;

\connect postgres
-- FORCE disconnects other programs, such as pgAdmin, from this database only.
DROP DATABASE surgam_dev WITH (FORCE);
\ir setup_local.sql

SELECT data_type AS id_type, count(*) AS id_columns
FROM information_schema.columns
WHERE table_schema = 'public' AND column_name = table_name || '_id'
GROUP BY data_type;

SELECT count(*) AS tables_with_audit_columns_last
FROM (
    SELECT (array_agg(column_name::text ORDER BY ordinal_position DESC))[1:4] AS last_four
    FROM information_schema.columns
    WHERE table_schema = 'public'
    GROUP BY table_name
) t
WHERE last_four = ARRAY['updt_usr_id', 'updt_ts', 'cre_usr_id', 'cre_ts'];

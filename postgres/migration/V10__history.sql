-- V10: history tables for regulated data. 17 new tables.
-- Before a row is updated or deleted, a trigger copies the old row to <table>_hist.
-- Each history row adds: what happened (chg_actn_cd), when (chg_ts) and who did it (chg_usr_id).
--
-- The application sets the user once per transaction:
--   SELECT set_config('app.usr_id', '<usr_id>', true);
-- Without it, an update uses the row's new updt_usr_id, and otherwise the database login is stored.

CREATE FUNCTION save_row_history() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE
    col_list text;
    val_list text;
    chg_by   text := nullif(current_setting('app.usr_id', true), '');
BEGIN
    IF chg_by IS NULL AND TG_OP = 'UPDATE' THEN
        IF NEW.updt_usr_id IS DISTINCT FROM OLD.updt_usr_id THEN
            chg_by := NEW.updt_usr_id;
        END IF;
    END IF;
    chg_by := left(coalesce(chg_by, session_user::text), 32);

    -- Reads the columns of the main table. If a new column is missing from the
    -- history table, the change fails instead of losing history silently.
    SELECT string_agg(quote_ident(attname), ', ' ORDER BY attnum),
           string_agg('($4).' || quote_ident(attname), ', ' ORDER BY attnum)
      INTO col_list, val_list
      FROM pg_attribute
     WHERE attrelid = TG_RELID AND attnum > 0 AND NOT attisdropped;

    EXECUTE format('INSERT INTO %I.%I (chg_actn_cd, chg_ts, chg_usr_id, %s) SELECT $1, $2, $3, %s',
                   TG_TABLE_SCHEMA, TG_TABLE_NAME || '_hist', col_list, val_list)
      USING TG_OP, CURRENT_TIMESTAMP, chg_by, OLD;
    RETURN NULL;
END;
$$;

CREATE TABLE usr_hist (
    usr_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_usr_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_usr_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE usr
);
CREATE INDEX ix_usr_hist_usr_id_chg_ts ON usr_hist (usr_id, chg_ts);
CREATE TRIGGER trg_usr_hist_upd AFTER UPDATE ON usr
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_usr_hist_del AFTER DELETE ON usr
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_usr_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON usr_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE prtnr_prfl_hist (
    prtnr_prfl_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_prtnr_prfl_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_prtnr_prfl_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE prtnr_prfl
);
CREATE INDEX ix_prtnr_prfl_hist_prtnr_prfl_id_chg_ts ON prtnr_prfl_hist (prtnr_prfl_id, chg_ts);
CREATE TRIGGER trg_prtnr_prfl_hist_upd AFTER UPDATE ON prtnr_prfl
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_prtnr_prfl_hist_del AFTER DELETE ON prtnr_prfl
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_prtnr_prfl_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON prtnr_prfl_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE ivstr_prfl_hist (
    ivstr_prfl_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ivstr_prfl_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_ivstr_prfl_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE ivstr_prfl
);
CREATE INDEX ix_ivstr_prfl_hist_ivstr_prfl_id_chg_ts ON ivstr_prfl_hist (ivstr_prfl_id, chg_ts);
CREATE TRIGGER trg_ivstr_prfl_hist_upd AFTER UPDATE ON ivstr_prfl
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_ivstr_prfl_hist_del AFTER DELETE ON ivstr_prfl
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_ivstr_prfl_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON ivstr_prfl_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE fmly_grp_mbr_hist (
    fmly_grp_mbr_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fmly_grp_mbr_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_fmly_grp_mbr_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE fmly_grp_mbr
);
CREATE INDEX ix_fmly_grp_mbr_hist_fmly_grp_mbr_id_chg_ts ON fmly_grp_mbr_hist (fmly_grp_mbr_id, chg_ts);
CREATE TRIGGER trg_fmly_grp_mbr_hist_upd AFTER UPDATE ON fmly_grp_mbr
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_fmly_grp_mbr_hist_del AFTER DELETE ON fmly_grp_mbr
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_fmly_grp_mbr_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON fmly_grp_mbr_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE onbrd_appl_hist (
    onbrd_appl_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_onbrd_appl_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_onbrd_appl_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE onbrd_appl
);
CREATE INDEX ix_onbrd_appl_hist_onbrd_appl_id_chg_ts ON onbrd_appl_hist (onbrd_appl_id, chg_ts);
CREATE TRIGGER trg_onbrd_appl_hist_upd AFTER UPDATE ON onbrd_appl
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_onbrd_appl_hist_del AFTER DELETE ON onbrd_appl
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_onbrd_appl_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON onbrd_appl_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE bnk_acct_hist (
    bnk_acct_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_bnk_acct_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_bnk_acct_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE bnk_acct
);
CREATE INDEX ix_bnk_acct_hist_bnk_acct_id_chg_ts ON bnk_acct_hist (bnk_acct_id, chg_ts);
CREATE TRIGGER trg_bnk_acct_hist_upd AFTER UPDATE ON bnk_acct
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_bnk_acct_hist_del AFTER DELETE ON bnk_acct
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_bnk_acct_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON bnk_acct_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE mndt_hist (
    mndt_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_mndt_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_mndt_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE mndt
);
CREATE INDEX ix_mndt_hist_mndt_id_chg_ts ON mndt_hist (mndt_id, chg_ts);
CREATE TRIGGER trg_mndt_hist_upd AFTER UPDATE ON mndt
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_mndt_hist_del AFTER DELETE ON mndt
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_mndt_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON mndt_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE nmne_hist (
    nmne_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_nmne_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_nmne_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE nmne
);
CREATE INDEX ix_nmne_hist_nmne_id_chg_ts ON nmne_hist (nmne_id, chg_ts);
CREATE TRIGGER trg_nmne_hist_upd AFTER UPDATE ON nmne
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_nmne_hist_del AFTER DELETE ON nmne
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_nmne_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON nmne_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE ord_hist (
    ord_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ord_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_ord_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE ord
);
CREATE INDEX ix_ord_hist_ord_id_chg_ts ON ord_hist (ord_id, chg_ts);
CREATE TRIGGER trg_ord_hist_upd AFTER UPDATE ON ord
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_ord_hist_del AFTER DELETE ON ord
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_ord_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON ord_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE ord_line_hist (
    ord_line_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ord_line_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_ord_line_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE ord_line
);
CREATE INDEX ix_ord_line_hist_ord_line_id_chg_ts ON ord_line_hist (ord_line_id, chg_ts);
CREATE TRIGGER trg_ord_line_hist_upd AFTER UPDATE ON ord_line
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_ord_line_hist_del AFTER DELETE ON ord_line
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_ord_line_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON ord_line_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE sip_plan_hist (
    sip_plan_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_sip_plan_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_sip_plan_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE sip_plan
);
CREATE INDEX ix_sip_plan_hist_sip_plan_id_chg_ts ON sip_plan_hist (sip_plan_id, chg_ts);
CREATE TRIGGER trg_sip_plan_hist_upd AFTER UPDATE ON sip_plan
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_sip_plan_hist_del AFTER DELETE ON sip_plan
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_sip_plan_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON sip_plan_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE sip_instl_hist (
    sip_instl_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_sip_instl_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_sip_instl_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE sip_instl
);
CREATE INDEX ix_sip_instl_hist_sip_instl_id_chg_ts ON sip_instl_hist (sip_instl_id, chg_ts);
CREATE TRIGGER trg_sip_instl_hist_upd AFTER UPDATE ON sip_instl
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_sip_instl_hist_del AFTER DELETE ON sip_instl
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_sip_instl_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON sip_instl_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE pymt_hist (
    pymt_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_pymt_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_pymt_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE pymt
);
CREATE INDEX ix_pymt_hist_pymt_id_chg_ts ON pymt_hist (pymt_id, chg_ts);
CREATE TRIGGER trg_pymt_hist_upd AFTER UPDATE ON pymt
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_pymt_hist_del AFTER DELETE ON pymt
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_pymt_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON pymt_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE folio_hist (
    folio_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_folio_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_folio_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE folio
);
CREATE INDEX ix_folio_hist_folio_id_chg_ts ON folio_hist (folio_id, chg_ts);
CREATE TRIGGER trg_folio_hist_upd AFTER UPDATE ON folio
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_folio_hist_del AFTER DELETE ON folio
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_folio_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON folio_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE txn_hist (
    txn_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_txn_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_txn_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE txn
);
CREATE INDEX ix_txn_hist_txn_id_chg_ts ON txn_hist (txn_id, chg_ts);
CREATE TRIGGER trg_txn_hist_upd AFTER UPDATE ON txn
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_txn_hist_del AFTER DELETE ON txn
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_txn_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON txn_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE exch_clnt_hist (
    exch_clnt_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_exch_clnt_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_exch_clnt_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE exch_clnt
);
CREATE INDEX ix_exch_clnt_hist_exch_clnt_id_chg_ts ON exch_clnt_hist (exch_clnt_id, chg_ts);
CREATE TRIGGER trg_exch_clnt_hist_upd AFTER UPDATE ON exch_clnt
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_exch_clnt_hist_del AFTER DELETE ON exch_clnt
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_exch_clnt_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON exch_clnt_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

CREATE TABLE folio_hldr_hist (
    folio_hldr_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_folio_hldr_hist PRIMARY KEY,
    chg_actn_cd VARCHAR(10) NOT NULL CONSTRAINT ck_folio_hldr_hist_chg_actn_cd CHECK (chg_actn_cd IN ('UPDATE','DELETE')),
    chg_ts TIMESTAMPTZ NOT NULL,
    chg_usr_id VARCHAR(32) NOT NULL,
    LIKE folio_hldr
);
CREATE INDEX ix_folio_hldr_hist_folio_hldr_id_chg_ts ON folio_hldr_hist (folio_hldr_id, chg_ts);
CREATE TRIGGER trg_folio_hldr_hist_upd AFTER UPDATE ON folio_hldr
    FOR EACH ROW WHEN (OLD.* IS DISTINCT FROM NEW.*) EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_folio_hldr_hist_del AFTER DELETE ON folio_hldr
    FOR EACH ROW EXECUTE FUNCTION save_row_history();
CREATE TRIGGER trg_folio_hldr_hist_no_chg BEFORE UPDATE OR DELETE OR TRUNCATE ON folio_hldr_hist
    FOR EACH STATEMENT EXECUTE FUNCTION reject_row_change();

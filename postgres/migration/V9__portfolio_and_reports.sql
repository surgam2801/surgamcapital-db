-- V9 (phase 5): portfolio and reports. 6 new tables,
-- plus the folio foreign keys left open in V7 and V8.

CREATE TABLE folio (
    folio_id      BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_folio PRIMARY KEY,
    folio_num     VARCHAR(40) NOT NULL,
    amc_id        BIGINT      NOT NULL CONSTRAINT fk_folio_amc_id REFERENCES amc_mstr (amc_mstr_id),
    ivstr_id      BIGINT      NOT NULL CONSTRAINT fk_folio_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    hldg_mode_cd  VARCHAR(20) NOT NULL DEFAULT 'SINGLE'
                  CONSTRAINT ck_folio_hldg_mode_cd CHECK (hldg_mode_cd IN ('SINGLE','JOINT','ANYONE_OR_SURVIVOR')),
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_folio_amc_id_folio_num UNIQUE (amc_id, folio_num)
);
CREATE INDEX ix_folio_ivstr_id ON folio (ivstr_id);

-- Second and third holders of a joint folio. The first holder is folio.ivstr_id.
-- The service must check that a SINGLE folio has none.
CREATE TABLE folio_hldr (
    folio_hldr_id   BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_folio_hldr PRIMARY KEY,
    folio_id        BIGINT       NOT NULL CONSTRAINT fk_folio_hldr_folio_id REFERENCES folio (folio_id),
    hldr_seq_num    SMALLINT     NOT NULL CONSTRAINT ck_folio_hldr_hldr_seq_num CHECK (hldr_seq_num IN (2, 3)),
    ivstr_id        BIGINT       CONSTRAINT fk_folio_hldr_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    full_nm         VARCHAR(200) NOT NULL,
    brth_dt         DATE,
    pan_encr_txt    TEXT,        -- AES-256-GCM
    pan_last_4_num  VARCHAR(4),
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32),
    CONSTRAINT ux_folio_hldr_folio_id_hldr_seq_num UNIQUE (folio_id, hldr_seq_num)
);
CREATE INDEX ix_folio_hldr_ivstr_id ON folio_hldr (ivstr_id);

ALTER TABLE nmne
    ADD CONSTRAINT fk_nmne_folio_id FOREIGN KEY (folio_id) REFERENCES folio (folio_id);

ALTER TABLE ord_line
    ADD CONSTRAINT fk_ord_line_folio_id FOREIGN KEY (folio_id) REFERENCES folio (folio_id);
ALTER TABLE sip_plan
    ADD CONSTRAINT fk_sip_plan_folio_id FOREIGN KEY (folio_id) REFERENCES folio (folio_id);

-- The only source for holdings. Amounts and units have no sign check, so a
-- registrar reversal can be stored as a negative row.
CREATE TABLE txn (
    txn_id         BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_txn PRIMARY KEY,
    folio_id       BIGINT        NOT NULL CONSTRAINT fk_txn_folio_id REFERENCES folio (folio_id),
    schm_id        BIGINT        NOT NULL CONSTRAINT fk_txn_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    ord_line_id    BIGINT        CONSTRAINT fk_txn_ord_line_id REFERENCES ord_line (ord_line_id),
    txn_typ_cd     VARCHAR(20)   NOT NULL
                   CONSTRAINT ck_txn_txn_typ_cd CHECK (txn_typ_cd IN ('PURCHASE','SIP','REDEMPTION','SWITCH_IN','SWITCH_OUT','IDCW')),
    trd_dt         DATE          NOT NULL,
    txn_amt        NUMERIC(18,2) NOT NULL,
    unt_qty        NUMERIC(18,4) NOT NULL DEFAULT 0,   -- 0 for an IDCW payout
    nav_amt        NUMERIC(18,6),
    src_cd         VARCHAR(30)   NOT NULL,             -- e.g. CAMS, KFINTECH
    src_ref_num    VARCHAR(200)  NOT NULL,
    cre_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id     VARCHAR(32),
    updt_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id    VARCHAR(32),
    CONSTRAINT ux_txn_src_cd_src_ref_num UNIQUE (src_cd, src_ref_num)   -- importing the same feed twice adds nothing
);
CREATE INDEX ix_txn_folio_id_schm_id_trd_dt ON txn (folio_id, schm_id, trd_dt);
CREATE INDEX ix_txn_schm_id ON txn (schm_id);
CREATE INDEX ix_txn_ord_line_id ON txn (ord_line_id);
CREATE TRIGGER trg_txn_no_del
    BEFORE DELETE ON txn
    FOR EACH ROW EXECUTE FUNCTION reject_row_change();

-- Rebuilt from transactions. Rebuild with INSERT ... ON CONFLICT (folio_id, schm_id)
-- DO UPDATE, not delete and insert, because ptfl_snpsht points here.
CREATE TABLE hldg (
    hldg_id              BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_hldg PRIMARY KEY,
    folio_id             BIGINT        NOT NULL CONSTRAINT fk_hldg_folio_id REFERENCES folio (folio_id),
    schm_id              BIGINT        NOT NULL CONSTRAINT fk_hldg_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    unt_qty              NUMERIC(18,4) NOT NULL CONSTRAINT ck_hldg_unt_qty CHECK (unt_qty >= 0),
    cost_amt             NUMERIC(18,2) NOT NULL,
    avg_nav_amt          NUMERIC(18,6),
    xirr_pct             NUMERIC(8,5),   -- percent; the job must cap or skip values of 1000 and above
    last_txn_dt          DATE,
    cre_ts               TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id           VARCHAR(32),
    updt_ts              TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id          VARCHAR(32),
    CONSTRAINT ux_hldg_folio_id_schm_id UNIQUE (folio_id, schm_id)
);
CREATE INDEX ix_hldg_schm_id ON hldg (schm_id);

CREATE TABLE ptfl_snpsht (
    ptfl_snpsht_id  BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ptfl_snpsht PRIMARY KEY,
    ivstr_id        BIGINT        NOT NULL CONSTRAINT fk_ptfl_snpsht_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    hldg_id         BIGINT        NOT NULL CONSTRAINT fk_ptfl_snpsht_hldg_id REFERENCES hldg (hldg_id),
    snpsht_dt       DATE          NOT NULL,
    invst_amt       NUMERIC(18,2) NOT NULL,
    mkt_val_amt     NUMERIC(18,2) NOT NULL,
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32),
    CONSTRAINT ux_ptfl_snpsht_hldg_id_snpsht_dt UNIQUE (hldg_id, snpsht_dt)   -- one row per holding per day
);
CREATE INDEX ix_ptfl_snpsht_ivstr_id_snpsht_dt ON ptfl_snpsht (ivstr_id, snpsht_dt);

CREATE TABLE rpt_file (
    rpt_file_id     BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_rpt_file PRIMARY KEY,
    ivstr_id        BIGINT      NOT NULL CONSTRAINT fk_rpt_file_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    rpt_typ_cd      VARCHAR(30) NOT NULL CONSTRAINT ck_rpt_file_rpt_typ_cd CHECK (rpt_typ_cd IN ('CAPITAL_GAINS','STATEMENT')),
    fin_yr_cd       VARCHAR(7)  NOT NULL CONSTRAINT ck_rpt_file_fin_yr_cd CHECK (fin_yr_cd ~ '^[0-9]{4}-[0-9]{2}$'),  -- e.g. 2026-27
    strg_key_txt    VARCHAR(500),
    sts_cd          VARCHAR(20) NOT NULL DEFAULT 'PENDING'
                    CONSTRAINT ck_rpt_file_sts_cd CHECK (sts_cd IN ('PENDING','READY','FAILED','EXPIRED')),
    expr_ts         TIMESTAMPTZ,
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32),
    CONSTRAINT ck_rpt_file_strg_key_txt CHECK (sts_cd <> 'READY' OR strg_key_txt IS NOT NULL)
);
CREATE INDEX ix_rpt_file_ivstr_id_fin_yr_cd ON rpt_file (ivstr_id, fin_yr_cd);
CREATE INDEX ix_rpt_file_expr_ts ON rpt_file (expr_ts);

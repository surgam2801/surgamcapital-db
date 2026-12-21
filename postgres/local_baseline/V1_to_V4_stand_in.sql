-- STAND-IN for the 21 tables that already exist as Flyway migrations V1 to V4
-- in surgamcapital-mobile/backend. The plan names these tables but does not list
-- their columns, so the columns here are ASSUMPTIONS.
-- Six tables (usr, aud_evnt, onbrd_appl, amc_mstr, mtl_fnd_schm, schm_bmrk) get their audit
-- columns in V5, after its new columns, so that the audit columns stay last.
-- Local use only: do NOT copy this file into the backend. Use the real V1 to V4 there.

-- Sign-in -------------------------------------------------------------------
CREATE TABLE usr (
    usr_id         BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_usr PRIMARY KEY,
    usr_nm         VARCHAR(50)  NOT NULL,
    email_addr     VARCHAR(254) NOT NULL,
    mob_num        VARCHAR(16)  NOT NULL,
    sts_cd         VARCHAR(30)  NOT NULL DEFAULT 'PENDING_VERIFICATION'
                   CONSTRAINT ck_usr_sts_cd CHECK (sts_cd IN ('PENDING_VERIFICATION','ACTIVE','LOCKED','DISABLED'))
);
CREATE UNIQUE INDEX ux_usr_usr_nm ON usr (lower(usr_nm));
CREATE UNIQUE INDEX ux_usr_email_addr ON usr (lower(email_addr));
CREATE UNIQUE INDEX ux_usr_mob_num ON usr (mob_num);

CREATE TABLE usr_cred (
    usr_cred_id          BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_usr_cred PRIMARY KEY,
    usr_id               BIGINT       NOT NULL CONSTRAINT ux_usr_cred_usr_id UNIQUE CONSTRAINT fk_usr_cred_usr_id REFERENCES usr (usr_id),
    pwd_hash             VARCHAR(255) NOT NULL,
    pwd_chg_ts           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    cre_ts               TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id           VARCHAR(32),
    updt_ts              TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id          VARCHAR(32)
);

CREATE TABLE usr_sess (
    usr_sess_id   BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_usr_sess PRIMARY KEY,
    usr_id        BIGINT      NOT NULL CONSTRAINT fk_usr_sess_usr_id REFERENCES usr (usr_id),
    ip_addr       INET,
    usr_agnt_txt  VARCHAR(500),
    last_seen_ts  TIMESTAMPTZ,
    expr_ts       TIMESTAMPTZ NOT NULL,
    rvk_ts        TIMESTAMPTZ,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32)
);
CREATE INDEX ix_usr_sess_usr_id ON usr_sess (usr_id);

CREATE TABLE rfrsh_tkn (
    rfrsh_tkn_id    BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_rfrsh_tkn PRIMARY KEY,
    sess_id         BIGINT       NOT NULL CONSTRAINT fk_rfrsh_tkn_sess_id REFERENCES usr_sess (usr_sess_id) ON DELETE CASCADE,
    tkn_hash        VARCHAR(128) NOT NULL CONSTRAINT ux_rfrsh_tkn_tkn_hash UNIQUE,
    rplc_tkn_id     BIGINT       CONSTRAINT fk_rfrsh_tkn_rplc_tkn_id REFERENCES rfrsh_tkn (rfrsh_tkn_id) ON DELETE SET NULL,
    expr_ts         TIMESTAMPTZ  NOT NULL,
    used_ts         TIMESTAMPTZ,
    rvk_ts          TIMESTAMPTZ,
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32)
);
CREATE INDEX ix_rfrsh_tkn_sess_id ON rfrsh_tkn (sess_id);

CREATE TABLE aud_evnt (
    aud_evnt_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_aud_evnt PRIMARY KEY,
    usr_id      BIGINT      CONSTRAINT fk_aud_evnt_usr_id REFERENCES usr (usr_id),
    evnt_typ_cd VARCHAR(80) NOT NULL,
    otcm_cd     VARCHAR(20) NOT NULL CONSTRAINT ck_aud_evnt_otcm_cd CHECK (otcm_cd IN ('SUCCESS','FAILURE'))
);

-- KYC -----------------------------------------------------------------------
CREATE TABLE onbrd_appl (
    onbrd_appl_id          BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_onbrd_appl PRIMARY KEY,
    usr_id                 BIGINT       NOT NULL CONSTRAINT fk_onbrd_appl_usr_id REFERENCES usr (usr_id),
    appl_ref_num           VARCHAR(40)  NOT NULL CONSTRAINT ux_onbrd_appl_appl_ref_num UNIQUE,
    sts_cd                 VARCHAR(40)  NOT NULL DEFAULT 'DRAFT',
    full_nm                VARCHAR(200),
    brth_dt                DATE,
    gndr_cd                VARCHAR(20),
    addr_line_1_txt        VARCHAR(200),
    addr_line_2_txt        VARCHAR(200),
    city_nm                VARCHAR(100),
    st_nm                  VARCHAR(100),
    pstl_cd                VARCHAR(6),
    tax_sts_cd             VARCHAR(40),
    pan_encr_txt           TEXT,        -- AES-256-GCM
    pan_last_4_num         VARCHAR(4),
    sbmt_ts                TIMESTAMPTZ
);
CREATE INDEX ix_onbrd_appl_usr_id ON onbrd_appl (usr_id);

CREATE TABLE onbrd_sts_hist (
    onbrd_sts_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_onbrd_sts_hist PRIMARY KEY,
    appl_id         BIGINT      NOT NULL CONSTRAINT fk_onbrd_sts_hist_appl_id REFERENCES onbrd_appl (onbrd_appl_id),
    from_sts_cd     VARCHAR(40),
    to_sts_cd       VARCHAR(40) NOT NULL,
    chg_by_usr_id   BIGINT      CONSTRAINT fk_onbrd_sts_hist_chg_by_usr_id REFERENCES usr (usr_id),
    rmrk_txt        VARCHAR(500),
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32)
);
CREATE INDEX ix_onbrd_sts_hist_appl_id_cre_ts ON onbrd_sts_hist (appl_id, cre_ts);

-- Fund research -------------------------------------------------------------
CREATE TABLE amc_mstr (
    amc_mstr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_amc_mstr PRIMARY KEY,
    amc_cd      VARCHAR(50)  NOT NULL CONSTRAINT ux_amc_mstr_amc_cd UNIQUE,
    amc_nm      VARCHAR(200) NOT NULL
);

CREATE TABLE schm_ctgry_mstr (
    schm_ctgry_mstr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_ctgry_mstr PRIMARY KEY,
    ctgry_cd     VARCHAR(80)  NOT NULL CONSTRAINT ux_schm_ctgry_mstr_ctgry_cd UNIQUE,
    ctgry_nm     VARCHAR(200) NOT NULL,
    asst_cls_cd  VARCHAR(30)  NOT NULL DEFAULT 'UNKNOWN',
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32)
);

CREATE TABLE mtl_fnd_schm (
    mtl_fnd_schm_id      BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_mtl_fnd_schm PRIMARY KEY,
    amc_id               BIGINT       NOT NULL CONSTRAINT fk_mtl_fnd_schm_amc_id REFERENCES amc_mstr (amc_mstr_id),
    ctgry_id             BIGINT       CONSTRAINT fk_mtl_fnd_schm_ctgry_id REFERENCES schm_ctgry_mstr (schm_ctgry_mstr_id),
    amfi_cd              VARCHAR(20)  NOT NULL CONSTRAINT ux_mtl_fnd_schm_amfi_cd UNIQUE,
    grwth_isin_cd        VARCHAR(12),
    rinvst_isin_cd       VARCHAR(12),
    schm_nm              VARCHAR(300) NOT NULL,
    sctgry_nm            VARCHAR(100),
    plan_typ_cd          VARCHAR(20)  CONSTRAINT ck_mtl_fnd_schm_plan_typ_cd CHECK (plan_typ_cd IN ('DIRECT','REGULAR')),
    optn_typ_cd          VARCHAR(20)  CONSTRAINT ck_mtl_fnd_schm_optn_typ_cd CHECK (optn_typ_cd IN ('GROWTH','IDCW')),
    risk_lvl_cd          VARCHAR(30),
    expn_ratio_pct       NUMERIC(8,5),
    exit_load_txt        VARCHAR(500),
    aum_amt              NUMERIC(18,2),
    min_sip_amt          NUMERIC(18,2),
    min_lmpsm_amt        NUMERIC(18,2),
    fnd_mgr_nm           VARCHAR(200),
    lnch_dt              DATE,
    ltst_nav_amt         NUMERIC(18,6),
    ltst_nav_dt          DATE
);
CREATE INDEX ix_mtl_fnd_schm_amc_id ON mtl_fnd_schm (amc_id);
CREATE INDEX ix_mtl_fnd_schm_ctgry_id ON mtl_fnd_schm (ctgry_id);
CREATE INDEX ix_mtl_fnd_schm_schm_nm ON mtl_fnd_schm (lower(schm_nm));

CREATE TABLE schm_bmrk (
    schm_bmrk_id    BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_bmrk PRIMARY KEY,
    schm_id         BIGINT       NOT NULL CONSTRAINT fk_schm_bmrk_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    bmrk_nm         VARCHAR(200) NOT NULL
);
CREATE INDEX ix_schm_bmrk_schm_id ON schm_bmrk (schm_id);

CREATE TABLE schm_nav_hist (
    schm_nav_hist_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_nav_hist PRIMARY KEY,
    schm_id     BIGINT        NOT NULL CONSTRAINT fk_schm_nav_hist_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    nav_dt      DATE          NOT NULL,
    nav_amt     NUMERIC(18,6) NOT NULL CONSTRAINT ck_schm_nav_hist_nav_amt CHECK (nav_amt >= 0),
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_schm_nav_hist_schm_id_nav_dt UNIQUE (schm_id, nav_dt)
);

CREATE TABLE schm_perf_snpsht (
    schm_perf_snpsht_id     BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_perf_snpsht PRIMARY KEY,
    schm_id                 BIGINT      NOT NULL CONSTRAINT fk_schm_perf_snpsht_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    as_of_dt                DATE        NOT NULL,
    rtn_1_mo_pct            NUMERIC(8,5),
    rtn_3_mo_pct            NUMERIC(8,5),
    rtn_6_mo_pct            NUMERIC(8,5),
    rtn_1_yr_pct            NUMERIC(8,5),
    rtn_3_yr_pct            NUMERIC(8,5),
    rtn_5_yr_pct            NUMERIC(8,5),
    rtn_10_yr_pct           NUMERIC(8,5),
    rtn_since_incpt_pct     NUMERIC(8,5),
    cre_ts                  TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id              VARCHAR(32),
    updt_ts                 TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id             VARCHAR(32),
    CONSTRAINT ux_schm_perf_snpsht_schm_id_as_of_dt UNIQUE (schm_id, as_of_dt)
);

CREATE TABLE schm_doc (
    schm_doc_id    BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_doc PRIMARY KEY,
    schm_id        BIGINT        NOT NULL CONSTRAINT fk_schm_doc_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    doc_typ_cd     VARCHAR(40)   NOT NULL,
    ttl_txt        VARCHAR(200)  NOT NULL,
    url_txt        VARCHAR(1000) NOT NULL,
    publ_dt        DATE,
    cre_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id     VARCHAR(32),
    updt_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id    VARCHAR(32)
);
CREATE INDEX ix_schm_doc_schm_id ON schm_doc (schm_id);

-- The plan keeps this table pointing at usr.usr_id, not ivstr_prfl.ivstr_prfl_id.
CREATE TABLE ivstr_schm_wtchlst (
    ivstr_schm_wtchlst_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ivstr_schm_wtchlst PRIMARY KEY,
    usr_id      BIGINT      NOT NULL CONSTRAINT fk_ivstr_schm_wtchlst_usr_id REFERENCES usr (usr_id),
    schm_id     BIGINT      NOT NULL CONSTRAINT fk_ivstr_schm_wtchlst_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_ivstr_schm_wtchlst_usr_id_schm_id UNIQUE (usr_id, schm_id)
);

-- Data import control -------------------------------------------------------
CREATE TABLE data_prvdr_mstr (
    data_prvdr_mstr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_data_prvdr_mstr PRIMARY KEY,
    prvdr_cd    VARCHAR(50)  NOT NULL CONSTRAINT ux_data_prvdr_mstr_prvdr_cd UNIQUE,
    prvdr_nm    VARCHAR(200) NOT NULL,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32)
);

CREATE TABLE data_sync_job (
    data_sync_job_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_data_sync_job PRIMARY KEY,
    prvdr_id         BIGINT       NOT NULL CONSTRAINT fk_data_sync_job_prvdr_id REFERENCES data_prvdr_mstr (data_prvdr_mstr_id),
    job_cd           VARCHAR(80)  NOT NULL CONSTRAINT ux_data_sync_job_job_cd UNIQUE,
    sched_exprsn_txt VARCHAR(100),
    enbl_ind         BOOLEAN      NOT NULL DEFAULT FALSE,
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32)
);

CREATE TABLE data_sync_exec (
    data_sync_exec_id  BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_data_sync_exec PRIMARY KEY,
    job_id             BIGINT      NOT NULL CONSTRAINT fk_data_sync_exec_job_id REFERENCES data_sync_job (data_sync_job_id),
    sts_cd             VARCHAR(20) NOT NULL CONSTRAINT ck_data_sync_exec_sts_cd CHECK (sts_cd IN ('RUNNING','SUCCESS','PARTIAL','FAILED')),
    strt_ts            TIMESTAMPTZ NOT NULL DEFAULT now(),
    fnsh_ts            TIMESTAMPTZ,
    read_rec_cnt       INTEGER     NOT NULL DEFAULT 0,
    wrtn_rec_cnt       INTEGER     NOT NULL DEFAULT 0,
    rej_rec_cnt        INTEGER     NOT NULL DEFAULT 0,
    err_msg_txt        TEXT,
    cre_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id         VARCHAR(32),
    updt_ts            TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id        VARCHAR(32)
);
CREATE INDEX ix_data_sync_exec_job_id_strt_ts ON data_sync_exec (job_id, strt_ts DESC);

CREATE TABLE data_qlty_issu (
    data_qlty_issu_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_data_qlty_issu PRIMARY KEY,
    exec_id       BIGINT      NOT NULL CONSTRAINT fk_data_qlty_issu_exec_id REFERENCES data_sync_exec (data_sync_exec_id),
    svrty_cd      VARCHAR(20) NOT NULL CONSTRAINT ck_data_qlty_issu_svrty_cd CHECK (svrty_cd IN ('INFO','WARNING','ERROR')),
    issu_cd       VARCHAR(80) NOT NULL,
    rec_key_txt   VARCHAR(200),
    dtl_txt       TEXT,
    rslv_ts       TIMESTAMPTZ,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32)
);
CREATE INDEX ix_data_qlty_issu_exec_id ON data_qlty_issu (exec_id);

CREATE TABLE amfi_sync_exec (
    amfi_sync_exec_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_amfi_sync_exec PRIMARY KEY,
    exec_id          BIGINT        CONSTRAINT fk_amfi_sync_exec_exec_id REFERENCES data_sync_exec (data_sync_exec_id),
    src_url_txt      VARCHAR(1000) NOT NULL,
    src_chksum_txt   VARCHAR(64),
    nav_dt           DATE,
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32)
);
CREATE INDEX ix_amfi_sync_exec_exec_id ON amfi_sync_exec (exec_id);

CREATE TABLE amfi_src_rec_aud (
    amfi_src_rec_aud_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_amfi_src_rec_aud PRIMARY KEY,
    amfi_exec_id       BIGINT      NOT NULL CONSTRAINT fk_amfi_src_rec_aud_amfi_exec_id REFERENCES amfi_sync_exec (amfi_sync_exec_id),
    line_num           INTEGER     NOT NULL,
    raw_rec_txt        TEXT        NOT NULL,
    otcm_cd            VARCHAR(20) NOT NULL CONSTRAINT ck_amfi_src_rec_aud_otcm_cd CHECK (otcm_cd IN ('ACCEPTED','REJECTED','SKIPPED')),
    err_msg_txt        VARCHAR(500),
    cre_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id         VARCHAR(32),
    updt_ts            TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id        VARCHAR(32)
);
CREATE INDEX ix_amfi_src_rec_aud_amfi_exec_id ON amfi_src_rec_aud (amfi_exec_id);

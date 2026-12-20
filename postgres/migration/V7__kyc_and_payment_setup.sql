-- V7 (phase 3): KYC and payment setup. 6 new tables.

-- Insert only: a withdrawal is a new row with gvn_ind = FALSE and wthdr_ts set.
CREATE TABLE cnsnt_rec (
    cnsnt_rec_id  BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_cnsnt_rec PRIMARY KEY,
    usr_id        BIGINT      NOT NULL CONSTRAINT fk_cnsnt_rec_usr_id REFERENCES usr (usr_id),
    prps_cd       VARCHAR(80) NOT NULL,
    txt_ver_cd    VARCHAR(40) NOT NULL,
    gvn_ind       BOOLEAN     NOT NULL,
    ip_addr       INET,
    gvn_ts        TIMESTAMPTZ,
    wthdr_ts      TIMESTAMPTZ,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ck_cnsnt_rec_gvn_ts CHECK (NOT gvn_ind OR gvn_ts IS NOT NULL)
);
CREATE INDEX ix_cnsnt_rec_usr_id_prps_cd_cre_ts ON cnsnt_rec (usr_id, prps_cd, cre_ts DESC);
CREATE TRIGGER trg_cnsnt_rec_insert_only
    BEFORE UPDATE OR DELETE ON cnsnt_rec
    FOR EACH ROW EXECUTE FUNCTION reject_row_change();

-- The file itself sits in encrypted object storage.
CREATE TABLE kyc_doc (
    kyc_doc_id      BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_kyc_doc PRIMARY KEY,
    appl_id         BIGINT       NOT NULL CONSTRAINT fk_kyc_doc_appl_id REFERENCES onbrd_appl (onbrd_appl_id),
    doc_typ_cd      VARCHAR(30)  NOT NULL CONSTRAINT ck_kyc_doc_doc_typ_cd CHECK (doc_typ_cd IN ('SELFIE')),
    strg_key_txt    VARCHAR(500) NOT NULL,
    sha256_hash     VARCHAR(64)  NOT NULL CONSTRAINT ck_kyc_doc_sha256_hash CHECK (sha256_hash ~ '^[0-9a-f]{64}$'),
    mtch_scr        NUMERIC(8,5),
    del_aftr_dt     DATE,
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32)
);
CREATE INDEX ix_kyc_doc_appl_id ON kyc_doc (appl_id);
CREATE INDEX ix_kyc_doc_del_aftr_dt ON kyc_doc (del_aftr_dt);

CREATE TABLE prvdr_evnt (
    prvdr_evnt_id      BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_prvdr_evnt PRIMARY KEY,
    prvdr_cd           VARCHAR(50)  NOT NULL,
    extl_evnt_id       VARCHAR(200) NOT NULL,
    evnt_typ_cd        VARCHAR(100) NOT NULL,
    pyld_json          JSONB        NOT NULL,
    sign_vld_ind       BOOLEAN      NOT NULL,
    proc_ts            TIMESTAMPTZ,
    err_txt            TEXT,
    cre_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id         VARCHAR(32),
    updt_ts            TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id        VARCHAR(32),
    CONSTRAINT ux_prvdr_evnt_prvdr_cd_extl_evnt_id UNIQUE (prvdr_cd, extl_evnt_id)   -- a repeated callback is processed once
);
CREATE INDEX ix_prvdr_evnt_cre_ts ON prvdr_evnt (cre_ts) WHERE proc_ts IS NULL;

CREATE TABLE bnk_acct (
    bnk_acct_id               BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_bnk_acct PRIMARY KEY,
    ivstr_id                  BIGINT       NOT NULL CONSTRAINT fk_bnk_acct_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    acct_num_encr_txt         TEXT         NOT NULL,   -- AES-256-GCM
    acct_last_4_num           VARCHAR(4)   NOT NULL,
    ifsc_cd                   VARCHAR(11)  NOT NULL CONSTRAINT ck_bnk_acct_ifsc_cd CHECK (ifsc_cd ~ '^[A-Z]{4}0[A-Z0-9]{6}$'),
    bnk_nm                    VARCHAR(200),
    acct_typ_cd               VARCHAR(20)  NOT NULL
                              CONSTRAINT ck_bnk_acct_acct_typ_cd CHECK (acct_typ_cd IN ('SAVINGS','CURRENT','NRE','NRO')),
    vrfy_sts_cd               VARCHAR(20)  NOT NULL DEFAULT 'PENDING'
                              CONSTRAINT ck_bnk_acct_vrfy_sts_cd CHECK (vrfy_sts_cd IN ('PENDING','VERIFIED','FAILED')),
    nm_mtch_scr               NUMERIC(8,5),
    prm_ind                   BOOLEAN      NOT NULL DEFAULT FALSE,
    cre_ts                    TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id                VARCHAR(32),
    updt_ts                   TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id               VARCHAR(32)
);
CREATE INDEX ix_bnk_acct_ivstr_id ON bnk_acct (ivstr_id);
CREATE UNIQUE INDEX ux_bnk_acct_ivstr_id ON bnk_acct (ivstr_id) WHERE prm_ind;

-- The service must accept only ACTIVE mandates for a SIP.
CREATE TABLE mndt (
    mndt_id          BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_mndt PRIMARY KEY,
    ivstr_id         BIGINT        NOT NULL CONSTRAINT fk_mndt_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    bnk_acct_id      BIGINT        NOT NULL CONSTRAINT fk_mndt_bnk_acct_id REFERENCES bnk_acct (bnk_acct_id),
    mndt_typ_cd      VARCHAR(20)   NOT NULL CONSTRAINT ck_mndt_mndt_typ_cd CHECK (mndt_typ_cd IN ('UPI_AUTOPAY','ENACH')),
    prvdr_ref_num    VARCHAR(200),
    umrn_num         VARCHAR(40)   CONSTRAINT ux_mndt_umrn_num UNIQUE,
    max_amt          NUMERIC(18,2) NOT NULL CONSTRAINT ck_mndt_max_amt CHECK (max_amt > 0),
    vld_from_dt      DATE,
    vld_to_dt        DATE,
    sts_cd           VARCHAR(20)   NOT NULL DEFAULT 'PENDING'
                     CONSTRAINT ck_mndt_sts_cd CHECK (sts_cd IN ('PENDING','ACTIVE','PAUSED','REJECTED','CANCELLED','EXPIRED')),
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32),
    CONSTRAINT ck_mndt_vld_to_dt CHECK (vld_to_dt IS NULL OR vld_to_dt >= vld_from_dt)
);
CREATE INDEX ix_mndt_ivstr_id ON mndt (ivstr_id);
CREATE INDEX ix_mndt_bnk_acct_id ON mndt (bnk_acct_id);

-- Follows the SEBI nomination circular of 29 May 2026: at most 3 nominees for each folio, with
-- name and relationship required, and date of birth required for a minor. The rest is optional.
-- A nominee row has a name. An opt-out is one row without nominee details.
-- folio_id is empty for the investor's default choice, used for folios without their own rows.
-- It gets its foreign key in V9, because the folio table is created there.
-- The service must check that either all or none of a folio's nominees have a share, that shares
-- add up to 100, and that a folio does not have both nominees and an opt-out.
CREATE TABLE nmne (
    nmne_id             BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_nmne PRIMARY KEY,
    ivstr_id            BIGINT       NOT NULL CONSTRAINT fk_nmne_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    folio_id            BIGINT,
    nmne_seq_num        SMALLINT     CONSTRAINT ck_nmne_nmne_seq_num CHECK (nmne_seq_num BETWEEN 1 AND 3),
    full_nm             VARCHAR(200),
    rltn_cd             VARCHAR(40),
    minor_ind           BOOLEAN      NOT NULL DEFAULT FALSE,
    brth_dt             DATE,
    shr_pct             NUMERIC(8,5) CONSTRAINT ck_nmne_shr_pct CHECK (shr_pct > 0 AND shr_pct <= 100),
    grdn_nm             VARCHAR(200),
    mob_num             VARCHAR(16),
    email_addr          VARCHAR(254),
    id_doc_typ_cd       VARCHAR(20)  CONSTRAINT ck_nmne_id_doc_typ_cd CHECK (id_doc_typ_cd IN ('PAN','AADHAAR','DRIVING_LICENCE','PASSPORT')),
    id_doc_num_encr_txt TEXT,        -- AES-256-GCM; for Aadhaar, only the last 4 digits
    opt_out_ind         BOOLEAN      NOT NULL DEFAULT FALSE,
    cre_ts              TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id          VARCHAR(32),
    updt_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id         VARCHAR(32),
    CONSTRAINT ck_nmne_opt_out_ind CHECK (
        (opt_out_ind AND NOT minor_ind
         AND num_nonnulls(nmne_seq_num, full_nm, rltn_cd, brth_dt, shr_pct, grdn_nm, mob_num,
                          email_addr, id_doc_typ_cd, id_doc_num_encr_txt) = 0)
        OR
        (NOT opt_out_ind AND num_nonnulls(nmne_seq_num, full_nm, rltn_cd) = 3)
    ),
    CONSTRAINT ck_nmne_brth_dt CHECK (NOT minor_ind OR brth_dt IS NOT NULL),
    CONSTRAINT ck_nmne_id_doc_num_encr_txt CHECK (num_nonnulls(id_doc_typ_cd, id_doc_num_encr_txt) IN (0, 2))
);
CREATE INDEX ix_nmne_ivstr_id ON nmne (ivstr_id);
CREATE INDEX ix_nmne_folio_id ON nmne (folio_id);
-- NULLS NOT DISTINCT (PostgreSQL 15 and later) makes these apply to the default rows as well.
CREATE UNIQUE INDEX ux_nmne_ivstr_id_folio_id_nmne_seq_num ON nmne (ivstr_id, folio_id, nmne_seq_num) NULLS NOT DISTINCT WHERE NOT opt_out_ind;
CREATE UNIQUE INDEX ux_nmne_ivstr_id_folio_id ON nmne (ivstr_id, folio_id) NULLS NOT DISTINCT WHERE opt_out_ind;

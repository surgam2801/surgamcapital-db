-- V5 (phase 1): new columns on 6 existing tables, plus 5 new tables:
-- prtnr_prfl, schm_rcmnd, schm_comm_rt,
-- bmrk_idx_val, cntnt_item.
-- Needs the V1 to V4 tables to be renamed to the naming standard first (users to usr, and so on).

-- The audit columns are added here, after the new columns, so that they stay last.
-- If a real table already has them, do not drop and re-add them: that would lose their values.
-- Changes to existing tables ------------------------------------------------
ALTER TABLE usr
    ADD COLUMN role_cd VARCHAR(20) NOT NULL DEFAULT 'INVESTOR'
        CONSTRAINT ck_usr_role_cd CHECK (role_cd IN ('INVESTOR','ADVISOR','OPERATIONS','ADMIN')),
    ADD COLUMN cre_ts      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN cre_usr_id  VARCHAR(32),
    ADD COLUMN updt_ts     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updt_usr_id VARCHAR(32);

ALTER TABLE aud_evnt
    ADD COLUMN enty_typ_cd VARCHAR(60),
    ADD COLUMN enty_id     BIGINT,
    ADD COLUMN ip_addr     INET,
    ADD COLUMN dtl_json    JSONB,   -- never PAN, Aadhaar, bank numbers, OTPs or tokens
    ADD COLUMN cre_ts      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN cre_usr_id  VARCHAR(32),
    ADD COLUMN updt_ts     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updt_usr_id VARCHAR(32);
CREATE INDEX ix_aud_evnt_enty_typ_cd_enty_id ON aud_evnt (enty_typ_cd, enty_id);
CREATE INDEX ix_aud_evnt_usr_id_cre_ts ON aud_evnt (usr_id, cre_ts DESC);

ALTER TABLE onbrd_appl
    ADD COLUMN kyc_sts_cd VARCHAR(30) NOT NULL DEFAULT 'NOT_STARTED'
        CONSTRAINT ck_onbrd_appl_kyc_sts_cd CHECK (kyc_sts_cd IN ('NOT_STARTED','OTP_SENT','SELFIE_REQUIRED','READY_TO_SUBMIT',
                              'UNDER_REVIEW','COMPLETED','REJECTED')),
    ADD COLUMN adhr_last_4_num      VARCHAR(4) CONSTRAINT ck_onbrd_appl_adhr_last_4_num CHECK (adhr_last_4_num ~ '^[0-9]{4}$'),  -- never the full number
    ADD COLUMN dtl_src_cd           VARCHAR(40),
    ADD COLUMN prvdr_sess_ref_num   VARCHAR(200),
    ADD COLUMN rej_rsn_txt          VARCHAR(500),
    ADD COLUMN cre_ts      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN cre_usr_id  VARCHAR(32),
    ADD COLUMN updt_ts     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updt_usr_id VARCHAR(32);

ALTER TABLE amc_mstr
    ADD COLUMN rta_cd VARCHAR(20) CONSTRAINT ck_amc_mstr_rta_cd CHECK (rta_cd IN ('CAMS','KFINTECH')),
    ADD COLUMN cre_ts      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN cre_usr_id  VARCHAR(32),
    ADD COLUMN updt_ts     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updt_usr_id VARCHAR(32);

-- prch_alwd_ind and sip_alwd_ind start FALSE, so no fund can be bought until
-- scheme data confirms it is open.
ALTER TABLE mtl_fnd_schm
    ADD COLUMN brws_grp_nm          VARCHAR(60),
    ADD COLUMN prch_alwd_ind        BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN sip_alwd_ind         BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN exch_schm_cd         VARCHAR(50),
    ADD COLUMN ctoff_tm             TIME,   -- Indian time
    ADD COLUMN cre_ts      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN cre_usr_id  VARCHAR(32),
    ADD COLUMN updt_ts     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updt_usr_id VARCHAR(32);

ALTER TABLE schm_bmrk
    ADD COLUMN bmrk_cd        VARCHAR(50),
    ADD COLUMN cre_ts      TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN cre_usr_id  VARCHAR(32),
    ADD COLUMN updt_ts     TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updt_usr_id VARCHAR(32);
CREATE INDEX ix_schm_bmrk_bmrk_cd ON schm_bmrk (bmrk_cd);

-- Rows that must never be deleted -------------------------------------------
CREATE FUNCTION reject_row_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION '% is not allowed on table %', TG_OP, TG_TABLE_NAME
        USING ERRCODE = 'restrict_violation';
END;
$$;

CREATE TRIGGER trg_aud_evnt_no_del
    BEFORE DELETE ON aud_evnt
    FOR EACH ROW EXECUTE FUNCTION reject_row_change();

-- New tables ----------------------------------------------------------------
CREATE TABLE prtnr_prfl (
    prtnr_prfl_id   BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_prtnr_prfl PRIMARY KEY,
    usr_id          BIGINT       CONSTRAINT ux_prtnr_prfl_usr_id UNIQUE CONSTRAINT fk_prtnr_prfl_usr_id REFERENCES usr (usr_id),
    dspl_nm         VARCHAR(200) NOT NULL,
    arn_num         VARCHAR(20)  NOT NULL CONSTRAINT ux_prtnr_prfl_arn_num UNIQUE,
    arn_expr_dt     DATE,
    euin_num        VARCHAR(20),
    phn_num         VARCHAR(16),
    sts_cd          VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE'
                    CONSTRAINT ck_prtnr_prfl_sts_cd CHECK (sts_cd IN ('ACTIVE','SUSPENDED','INACTIVE')),
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32)
);
COMMENT ON TABLE prtnr_prfl IS 'Shown as the advisor in the app';

CREATE TABLE schm_rcmnd (
    schm_rcmnd_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_rcmnd PRIMARY KEY,
    schm_id       BIGINT      NOT NULL CONSTRAINT fk_schm_rcmnd_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    prtnr_id      BIGINT      CONSTRAINT fk_schm_rcmnd_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    note_txt      TEXT,
    core_pick_ind BOOLEAN     NOT NULL DEFAULT FALSE,
    sort_seq_num  INTEGER     NOT NULL DEFAULT 0,
    vld_from_dt   DATE        NOT NULL,
    vld_to_dt     DATE,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ck_schm_rcmnd_vld_to_dt CHECK (vld_to_dt IS NULL OR vld_to_dt >= vld_from_dt)
);
COMMENT ON COLUMN schm_rcmnd.prtnr_id IS 'Empty means firm-wide';
CREATE INDEX ix_schm_rcmnd_schm_id ON schm_rcmnd (schm_id);
CREATE INDEX ix_schm_rcmnd_prtnr_id ON schm_rcmnd (prtnr_id);

CREATE TABLE schm_comm_rt (
    schm_comm_rt_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_schm_comm_rt PRIMARY KEY,
    schm_id         BIGINT       NOT NULL CONSTRAINT fk_schm_comm_rt_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    trl_pct         NUMERIC(8,5) NOT NULL CONSTRAINT ck_schm_comm_rt_trl_pct CHECK (trl_pct BETWEEN 0 AND 100),
    eff_from_dt     DATE         NOT NULL,
    eff_to_dt       DATE,
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32),
    CONSTRAINT ux_schm_comm_rt_schm_id_eff_from_dt UNIQUE (schm_id, eff_from_dt),
    CONSTRAINT ck_schm_comm_rt_eff_to_dt CHECK (eff_to_dt IS NULL OR eff_to_dt >= eff_from_dt)
);

CREATE TABLE bmrk_idx_val (
    bmrk_idx_val_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_bmrk_idx_val PRIMARY KEY,
    bmrk_cd         VARCHAR(50)   NOT NULL,
    val_dt          DATE          NOT NULL,
    close_val       NUMERIC(18,6) NOT NULL CONSTRAINT ck_bmrk_idx_val_close_val CHECK (close_val > 0),
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32),
    CONSTRAINT ux_bmrk_idx_val_bmrk_cd_val_dt UNIQUE (bmrk_cd, val_dt)
);

-- cntnt_ver_num is the published text version, so earlier legal text is kept.
CREATE TABLE cntnt_item (
    cntnt_item_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_cntnt_item PRIMARY KEY,
    item_typ_cd   VARCHAR(20)  NOT NULL CONSTRAINT ck_cntnt_item_item_typ_cd CHECK (item_typ_cd IN ('ARTICLE','PAGE')),
    slug_txt      VARCHAR(120) NOT NULL,
    lang_cd       VARCHAR(5)   NOT NULL DEFAULT 'en' CONSTRAINT ck_cntnt_item_lang_cd CHECK (lang_cd IN ('en','hi','mr')),
    ttl_txt       VARCHAR(300) NOT NULL,
    smry_txt      VARCHAR(1000),
    icon_cd       VARCHAR(60),
    body_json     JSONB        NOT NULL,   -- articles: list of {heading, body} sections
    cntnt_ver_num INTEGER      NOT NULL DEFAULT 1 CONSTRAINT ck_cntnt_item_cntnt_ver_num CHECK (cntnt_ver_num > 0),
    publ_ts       TIMESTAMPTZ,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_cntnt_item_item_typ_cd_slug_txt_lang_cd_cntnt_ver_num UNIQUE (item_typ_cd, slug_txt, lang_cd, cntnt_ver_num)
);

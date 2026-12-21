-- V6 (phase 2): investor, family, goals and support. 10 new tables.

-- Names and birth details stay empty until KYC verifies them.
CREATE TABLE ivstr_prfl (
    ivstr_prfl_id   BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ivstr_prfl PRIMARY KEY,
    usr_id          BIGINT      NOT NULL CONSTRAINT ux_ivstr_prfl_usr_id UNIQUE CONSTRAINT fk_ivstr_prfl_usr_id REFERENCES usr (usr_id),
    full_nm         VARCHAR(200),
    brth_dt         DATE,
    gndr_cd         VARCHAR(20),
    tax_sts_cd      VARCHAR(40),
    prtnr_id        BIGINT      CONSTRAINT fk_ivstr_prfl_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    nxt_rvw_dt      DATE,
    lang_cd         VARCHAR(5)  NOT NULL DEFAULT 'en'    CONSTRAINT ck_ivstr_prfl_lang_cd CHECK (lang_cd IN ('en','hi','mr')),
    theme_cd        VARCHAR(10) NOT NULL DEFAULT 'light' CONSTRAINT ck_ivstr_prfl_theme_cd CHECK (theme_cd IN ('light','dark','rose')),
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32)
);
CREATE INDEX ix_ivstr_prfl_prtnr_id ON ivstr_prfl (prtnr_id);

CREATE TABLE fmly_grp (
    fmly_grp_id          BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fmly_grp PRIMARY KEY,
    fmly_grp_nm          VARCHAR(120) NOT NULL,
    prm_ivstr_id         BIGINT       NOT NULL CONSTRAINT fk_fmly_grp_prm_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    cre_ts               TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id           VARCHAR(32),
    updt_ts              TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id          VARCHAR(32)
);
CREATE INDEX ix_fmly_grp_prm_ivstr_id ON fmly_grp (prm_ivstr_id);

-- The API must show another member's data only when accs_sts_cd is GRANTED.
CREATE TABLE fmly_grp_mbr (
    fmly_grp_mbr_id  BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fmly_grp_mbr PRIMARY KEY,
    fmly_grp_id      BIGINT       NOT NULL CONSTRAINT fk_fmly_grp_mbr_fmly_grp_id REFERENCES fmly_grp (fmly_grp_id),
    ivstr_id         BIGINT       NOT NULL CONSTRAINT fk_fmly_grp_mbr_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    dspl_nm          VARCHAR(120) NOT NULL,
    rltn_cd          VARCHAR(40)  NOT NULL,
    accs_sts_cd      VARCHAR(20)  NOT NULL DEFAULT 'INVITED'
                     CONSTRAINT ck_fmly_grp_mbr_accs_sts_cd CHECK (accs_sts_cd IN ('INVITED','GRANTED','REVOKED')),
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32),
    CONSTRAINT ux_fmly_grp_mbr_fmly_grp_id_ivstr_id UNIQUE (fmly_grp_id, ivstr_id)
);
CREATE INDEX ix_fmly_grp_mbr_ivstr_id ON fmly_grp_mbr (ivstr_id);

-- Goals ---------------------------------------------------------------------
-- Saved amount and current SIP are calculated from holdings and SIPs, not stored.
CREATE TABLE goal (
    goal_id               BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_goal PRIMARY KEY,
    ivstr_id              BIGINT        NOT NULL CONSTRAINT fk_goal_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    goal_typ_cd           VARCHAR(40),
    goal_nm               VARCHAR(120)  NOT NULL,
    curr_amt              NUMERIC(18,2) CONSTRAINT ck_goal_curr_amt CHECK (curr_amt > 0),
    tgt_amt               NUMERIC(18,2) NOT NULL CONSTRAINT ck_goal_tgt_amt CHECK (tgt_amt > 0),
    tgt_yr                SMALLINT      NOT NULL CONSTRAINT ck_goal_tgt_yr CHECK (tgt_yr BETWEEN 2000 AND 2200),
    infl_pct              NUMERIC(8,5),
    rtn_pct               NUMERIC(8,5),
    reqd_mo_sip_amt    NUMERIC(18,2) CONSTRAINT ck_goal_reqd_mo_sip_amt CHECK (reqd_mo_sip_amt >= 0),
    sts_cd                VARCHAR(20)   NOT NULL DEFAULT 'ACTIVE'
                          CONSTRAINT ck_goal_sts_cd CHECK (sts_cd IN ('ACTIVE','ACHIEVED','CLOSED')),
    cre_ts                TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id            VARCHAR(32),
    updt_ts               TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id           VARCHAR(32)
);
CREATE INDEX ix_goal_ivstr_id ON goal (ivstr_id);

-- The service must check that a goal's current lines add up to 100.
CREATE TABLE goal_plan_line (
    goal_plan_line_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_goal_plan_line PRIMARY KEY,
    goal_id     BIGINT       NOT NULL CONSTRAINT fk_goal_plan_line_goal_id REFERENCES goal (goal_id),
    schm_id     BIGINT       NOT NULL CONSTRAINT fk_goal_plan_line_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    shr_pct     NUMERIC(8,5) NOT NULL CONSTRAINT ck_goal_plan_line_shr_pct CHECK (shr_pct > 0 AND shr_pct <= 100),
    set_by_usr_id BIGINT       CONSTRAINT fk_goal_plan_line_set_by_usr_id REFERENCES usr (usr_id),   -- empty means system default
    vld_from_dt DATE         NOT NULL,
    vld_to_dt   DATE,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ck_goal_plan_line_vld_to_dt CHECK (vld_to_dt IS NULL OR vld_to_dt >= vld_from_dt)
);
CREATE INDEX ix_goal_plan_line_schm_id ON goal_plan_line (schm_id);
CREATE INDEX ix_goal_plan_line_goal_id ON goal_plan_line (goal_id);
CREATE UNIQUE INDEX ux_goal_plan_line_goal_id_schm_id ON goal_plan_line (goal_id, schm_id) WHERE vld_to_dt IS NULL;

CREATE TABLE tgt_alloc (
    tgt_alloc_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_tgt_alloc PRIMARY KEY,
    ivstr_id     BIGINT       NOT NULL CONSTRAINT fk_tgt_alloc_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    asst_cls_cd  VARCHAR(30)  NOT NULL,
    tgt_pct      NUMERIC(8,5) NOT NULL CONSTRAINT ck_tgt_alloc_tgt_pct CHECK (tgt_pct BETWEEN 0 AND 100),
    set_by_usr_id BIGINT       CONSTRAINT fk_tgt_alloc_set_by_usr_id REFERENCES usr (usr_id),
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_tgt_alloc_ivstr_id_asst_cls_cd UNIQUE (ivstr_id, asst_cls_cd)
);

-- Support -------------------------------------------------------------------
CREATE TABLE asstnt_topic (
    asstnt_topic_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_asstnt_topic PRIMARY KEY,
    topic_cd    VARCHAR(80) NOT NULL,
    lang_cd     VARCHAR(5)  NOT NULL DEFAULT 'en' CONSTRAINT ck_asstnt_topic_lang_cd CHECK (lang_cd IN ('en','hi','mr')),
    kywd_txt    TEXT[]      NOT NULL DEFAULT '{}',
    ans_txt     TEXT        NOT NULL,
    actn_json   JSONB       NOT NULL DEFAULT '[]',   -- list of {label, route}
    ofr_team_ind BOOLEAN     NOT NULL DEFAULT FALSE,
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_asstnt_topic_topic_cd_lang_cd UNIQUE (topic_cd, lang_cd)
);

CREATE TABLE supp_cnvrs (
    supp_cnvrs_id    BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_supp_cnvrs PRIMARY KEY,
    usr_id           BIGINT      NOT NULL CONSTRAINT fk_supp_cnvrs_usr_id REFERENCES usr (usr_id),
    prtnr_id         BIGINT      CONSTRAINT fk_supp_cnvrs_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    sts_cd           VARCHAR(20) NOT NULL DEFAULT 'OPEN' CONSTRAINT ck_supp_cnvrs_sts_cd CHECK (sts_cd IN ('OPEN','CLOSED')),
    last_msg_ts      TIMESTAMPTZ,
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32)
);
CREATE INDEX ix_supp_cnvrs_usr_id ON supp_cnvrs (usr_id);
CREATE INDEX ix_supp_cnvrs_prtnr_id ON supp_cnvrs (prtnr_id);

CREATE TABLE supp_msg (
    supp_msg_id      BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_supp_msg PRIMARY KEY,
    cnvrs_id         BIGINT      CONSTRAINT fk_supp_msg_cnvrs_id REFERENCES supp_cnvrs (supp_cnvrs_id),
    sndr_typ_cd      VARCHAR(20) NOT NULL CONSTRAINT ck_supp_msg_sndr_typ_cd CHECK (sndr_typ_cd IN ('INVESTOR','ASSISTANT','ADVISOR')),
    body_txt         TEXT        NOT NULL,
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32)
);
COMMENT ON COLUMN supp_msg.cnvrs_id IS 'Empty for signed-out questions';
CREATE INDEX ix_supp_msg_cnvrs_id_cre_ts ON supp_msg (cnvrs_id, cre_ts);

CREATE TABLE clbk_rqst (
    clbk_rqst_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_clbk_rqst PRIMARY KEY,
    ref_num      VARCHAR(40)  NOT NULL CONSTRAINT ux_clbk_rqst_ref_num UNIQUE,
    usr_id       BIGINT       CONSTRAINT fk_clbk_rqst_usr_id REFERENCES usr (usr_id),
    mob_num      VARCHAR(16),
    topic_txt    VARCHAR(200) NOT NULL,
    slot_strt_ts TIMESTAMPTZ  NOT NULL,
    slot_end_ts  TIMESTAMPTZ  NOT NULL,
    sts_cd       VARCHAR(20)  NOT NULL DEFAULT 'REQUESTED'
                 CONSTRAINT ck_clbk_rqst_sts_cd CHECK (sts_cd IN ('REQUESTED','ASSIGNED','COMPLETED','CANCELLED')),
    asgn_to_usr_id BIGINT       CONSTRAINT fk_clbk_rqst_asgn_to_usr_id REFERENCES usr (usr_id),
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ck_clbk_rqst_slot_end_ts CHECK (slot_end_ts > slot_strt_ts),
    CONSTRAINT ck_clbk_rqst_mob_num CHECK (usr_id IS NOT NULL OR mob_num IS NOT NULL)   -- signed out needs a mobile number
);
CREATE INDEX ix_clbk_rqst_usr_id ON clbk_rqst (usr_id);
CREATE INDEX ix_clbk_rqst_slot_strt_ts ON clbk_rqst (slot_strt_ts) WHERE sts_cd IN ('REQUESTED','ASSIGNED');

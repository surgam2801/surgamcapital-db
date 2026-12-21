-- V8 (phase 4): orders and SIPs. 6 new tables.
-- ord_line.folio_id and sip_plan.folio_id get their foreign keys in V9,
-- because the folio table is created there.

-- The investor's client code (UCC) on an exchange platform. Every order sent there needs one.
CREATE TABLE exch_clnt (
    exch_clnt_id  BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_exch_clnt PRIMARY KEY,
    ivstr_id      BIGINT      NOT NULL CONSTRAINT fk_exch_clnt_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    exch_cd       VARCHAR(20) NOT NULL CONSTRAINT ck_exch_clnt_exch_cd CHECK (exch_cd IN ('BSE_STAR_MF','NSE_MF')),
    clnt_cd       VARCHAR(20) NOT NULL,
    hldg_mode_cd  VARCHAR(20) NOT NULL DEFAULT 'SINGLE'
                  CONSTRAINT ck_exch_clnt_hldg_mode_cd CHECK (hldg_mode_cd IN ('SINGLE','JOINT','ANYONE_OR_SURVIVOR')),
    sts_cd        VARCHAR(20) NOT NULL DEFAULT 'PENDING'
                  CONSTRAINT ck_exch_clnt_sts_cd CHECK (sts_cd IN ('PENDING','ACTIVE','REJECTED','INACTIVE')),
    rej_rsn_txt   VARCHAR(500),
    cre_ts        TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id    VARCHAR(32),
    updt_ts       TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id   VARCHAR(32),
    CONSTRAINT ux_exch_clnt_exch_cd_clnt_cd UNIQUE (exch_cd, clnt_cd)
);
CREATE INDEX ix_exch_clnt_ivstr_id ON exch_clnt (ivstr_id);

-- An order is only an instruction. Holdings change when units are confirmed.
CREATE TABLE ord (
    ord_id           BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ord PRIMARY KEY,
    ref_num          VARCHAR(40)   NOT NULL CONSTRAINT ux_ord_ref_num UNIQUE,
    ivstr_id         BIGINT        NOT NULL CONSTRAINT fk_ord_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    prtnr_id         BIGINT        CONSTRAINT fk_ord_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    exch_clnt_id     BIGINT        CONSTRAINT fk_ord_exch_clnt_id REFERENCES exch_clnt (exch_clnt_id),   -- the service must require it before sending
    euin_num         VARCHAR(10)   CONSTRAINT ck_ord_euin_num CHECK (euin_num ~ '^E'),
    euin_decl_ind    BOOLEAN       NOT NULL,   -- no default: the app must state it for every order
    ord_typ_cd       VARCHAR(20)   NOT NULL CONSTRAINT ck_ord_ord_typ_cd CHECK (ord_typ_cd IN ('SIP','LUMPSUM','REDEMPTION')),
    goal_id          BIGINT        CONSTRAINT fk_ord_goal_id REFERENCES goal (goal_id),
    tot_amt          NUMERIC(18,2) CONSTRAINT ck_ord_tot_amt CHECK (tot_amt > 0),
    sts_cd           VARCHAR(20)   NOT NULL DEFAULT 'PENDING'
                     CONSTRAINT ck_ord_sts_cd CHECK (sts_cd IN ('PENDING','PROCESSING','SUCCESSFUL','FAILED')),
    otp_vrfy_ts      TIMESTAMPTZ,
    idmpt_key_txt    VARCHAR(100)  NOT NULL,
    cre_ts           TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id       VARCHAR(32),
    updt_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id      VARCHAR(32),
    CONSTRAINT ux_ord_ivstr_id_idmpt_key_txt UNIQUE (ivstr_id, idmpt_key_txt),   -- a retry cannot invest twice
    CONSTRAINT ck_ord_euin_decl_ind CHECK (NOT euin_decl_ind OR euin_num IS NOT NULL),
    -- a redemption by units has no amount until the NAV is known
    CONSTRAINT ck_ord_tot_amt_reqd CHECK (ord_typ_cd = 'REDEMPTION' OR tot_amt IS NOT NULL)
);
CREATE INDEX ix_ord_ivstr_id_cre_ts ON ord (ivstr_id, cre_ts DESC);
CREATE INDEX ix_ord_prtnr_id ON ord (prtnr_id);
CREATE INDEX ix_ord_exch_clnt_id ON ord (exch_clnt_id);
CREATE INDEX ix_ord_goal_id ON ord (goal_id);
CREATE INDEX ix_ord_cre_ts ON ord (cre_ts) WHERE sts_cd IN ('PENDING','PROCESSING');
CREATE TRIGGER trg_ord_no_del
    BEFORE DELETE ON ord
    FOR EACH ROW EXECUTE FUNCTION reject_row_change();

-- rdm_all_ind covers the API's "redeem all units" choice.
CREATE TABLE ord_line (
    ord_line_id        BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ord_line PRIMARY KEY,
    ord_id             BIGINT        NOT NULL CONSTRAINT fk_ord_line_ord_id REFERENCES ord (ord_id),
    schm_id            BIGINT        NOT NULL CONSTRAINT fk_ord_line_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    folio_id           BIGINT,
    ord_line_amt       NUMERIC(18,2) CONSTRAINT ck_ord_line_ord_line_amt CHECK (ord_line_amt > 0),
    unt_qty            NUMERIC(18,4) CONSTRAINT ck_ord_line_unt_qty CHECK (unt_qty > 0),
    rdm_all_ind        BOOLEAN       NOT NULL DEFAULT FALSE,
    exch_ord_id        VARCHAR(100),
    sts_cd             VARCHAR(20)   NOT NULL DEFAULT 'PENDING'
                       CONSTRAINT ck_ord_line_sts_cd CHECK (sts_cd IN ('PENDING','SUBMITTED','ALLOTTED','REJECTED','FAILED')),
    rej_rsn_txt        VARCHAR(500),
    allot_unt_qty      NUMERIC(18,4),
    allot_nav_amt      NUMERIC(18,6),
    allot_dt           DATE,
    cre_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id         VARCHAR(32),
    updt_ts            TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id        VARCHAR(32),
    CONSTRAINT ck_ord_line_rdm_all_ind CHECK (rdm_all_ind OR ord_line_amt IS NOT NULL OR unt_qty IS NOT NULL)
);
CREATE INDEX ix_ord_line_ord_id ON ord_line (ord_id);
CREATE INDEX ix_ord_line_schm_id ON ord_line (schm_id);
CREATE INDEX ix_ord_line_folio_id ON ord_line (folio_id);
CREATE INDEX ix_ord_line_exch_ord_id ON ord_line (exch_ord_id);

CREATE TABLE sip_plan (
    sip_plan_id         BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_sip_plan PRIMARY KEY,
    ord_line_id         BIGINT        NOT NULL CONSTRAINT ux_sip_plan_ord_line_id UNIQUE CONSTRAINT fk_sip_plan_ord_line_id REFERENCES ord_line (ord_line_id),
    ivstr_id            BIGINT        NOT NULL CONSTRAINT fk_sip_plan_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    schm_id             BIGINT        NOT NULL CONSTRAINT fk_sip_plan_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    folio_id            BIGINT,
    goal_id             BIGINT        CONSTRAINT fk_sip_plan_goal_id REFERENCES goal (goal_id),
    mndt_id             BIGINT        NOT NULL CONSTRAINT fk_sip_plan_mndt_id REFERENCES mndt (mndt_id),
    sip_amt             NUMERIC(18,2) NOT NULL CONSTRAINT ck_sip_plan_sip_amt CHECK (sip_amt > 0),
    sip_dy_num          SMALLINT      NOT NULL CONSTRAINT ck_sip_plan_sip_dy_num CHECK (sip_dy_num BETWEEN 1 AND 28),
    step_up_pct         NUMERIC(8,5)  CONSTRAINT ck_sip_plan_step_up_pct CHECK (step_up_pct > 0),
    step_up_freq_cd     VARCHAR(20)   CONSTRAINT ck_sip_plan_step_up_freq_cd CHECK (step_up_freq_cd IN ('QUARTERLY','HALF_YEARLY','YEARLY')),
    strt_dt             DATE          NOT NULL,
    end_dt              DATE,
    nxt_instl_dt        DATE,
    paus_untl_dt        DATE,
    sts_cd              VARCHAR(20)   NOT NULL DEFAULT 'PENDING'
                        CONSTRAINT ck_sip_plan_sts_cd CHECK (sts_cd IN ('PENDING','ACTIVE','PAUSED','STOPPED','COMPLETED')),
    cre_ts              TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id          VARCHAR(32),
    updt_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id         VARCHAR(32),
    CONSTRAINT ck_sip_plan_step_up_pair CHECK (num_nonnulls(step_up_pct, step_up_freq_cd) IN (0, 2)),
    CONSTRAINT ck_sip_plan_end_dt CHECK (end_dt IS NULL OR end_dt >= strt_dt)
);
CREATE INDEX ix_sip_plan_ivstr_id ON sip_plan (ivstr_id);
CREATE INDEX ix_sip_plan_schm_id ON sip_plan (schm_id);
CREATE INDEX ix_sip_plan_folio_id ON sip_plan (folio_id);
CREATE INDEX ix_sip_plan_goal_id ON sip_plan (goal_id);
CREATE INDEX ix_sip_plan_mndt_id ON sip_plan (mndt_id);
CREATE INDEX ix_sip_plan_nxt_instl_dt ON sip_plan (nxt_instl_dt) WHERE sts_cd = 'ACTIVE';

CREATE TABLE sip_instl (
    sip_instl_id    BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_sip_instl PRIMARY KEY,
    sip_plan_id     BIGINT        NOT NULL CONSTRAINT fk_sip_instl_sip_plan_id REFERENCES sip_plan (sip_plan_id),
    instl_num       INTEGER       NOT NULL CONSTRAINT ck_sip_instl_instl_num CHECK (instl_num > 0),
    due_dt          DATE          NOT NULL,
    instl_amt       NUMERIC(18,2) NOT NULL CONSTRAINT ck_sip_instl_instl_amt CHECK (instl_amt > 0),
    sts_cd          VARCHAR(20)   NOT NULL DEFAULT 'DUE'
                    CONSTRAINT ck_sip_instl_sts_cd CHECK (sts_cd IN ('DUE','SUBMITTED','PAID','ALLOTTED','FAILED','SKIPPED')),
    fail_rsn_txt    VARCHAR(500),
    cre_ts          TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id      VARCHAR(32),
    updt_ts         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id     VARCHAR(32),
    CONSTRAINT ux_sip_instl_sip_plan_id_instl_num UNIQUE (sip_plan_id, instl_num)
);
CREATE INDEX ix_sip_instl_due_dt ON sip_instl (due_dt) WHERE sts_cd IN ('DUE','SUBMITTED','PAID');

CREATE TABLE pymt (
    pymt_id            BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_pymt PRIMARY KEY,
    ord_id             BIGINT        CONSTRAINT fk_pymt_ord_id REFERENCES ord (ord_id),
    sip_instl_id       BIGINT        CONSTRAINT fk_pymt_sip_instl_id REFERENCES sip_instl (sip_instl_id),
    bnk_acct_id        BIGINT        CONSTRAINT fk_pymt_bnk_acct_id REFERENCES bnk_acct (bnk_acct_id),
    mndt_id            BIGINT        CONSTRAINT fk_pymt_mndt_id REFERENCES mndt (mndt_id),
    prvdr_ref_num      VARCHAR(200),
    pymt_mthd_cd       VARCHAR(20)   NOT NULL
                       CONSTRAINT ck_pymt_pymt_mthd_cd CHECK (pymt_mthd_cd IN ('UPI','NET_BANKING','UPI_AUTOPAY','ENACH')),
    pymt_amt           NUMERIC(18,2) NOT NULL CONSTRAINT ck_pymt_pymt_amt CHECK (pymt_amt > 0),
    sts_cd             VARCHAR(20)   NOT NULL DEFAULT 'PENDING'
                       CONSTRAINT ck_pymt_sts_cd CHECK (sts_cd IN ('PENDING','PROCESSING','SUCCESSFUL','FAILED','REFUNDED')),
    paid_ts            TIMESTAMPTZ,
    cre_ts             TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id         VARCHAR(32),
    updt_ts            TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id        VARCHAR(32),
    CONSTRAINT ck_pymt_ord_id CHECK (num_nonnulls(ord_id, sip_instl_id) = 1)   -- one order or one instalment
);
CREATE INDEX ix_pymt_ord_id ON pymt (ord_id);
CREATE INDEX ix_pymt_sip_instl_id ON pymt (sip_instl_id);
CREATE INDEX ix_pymt_bnk_acct_id ON pymt (bnk_acct_id);
CREATE INDEX ix_pymt_mndt_id ON pymt (mndt_id);
CREATE INDEX ix_pymt_prvdr_ref_num ON pymt (prvdr_ref_num);

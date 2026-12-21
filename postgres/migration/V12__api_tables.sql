-- V12: 24 tables that only the API had. They hold one-time codes, exchange records, compliance
-- alerts, distributor payouts, the risk questionnaire and the fund scoring rules.
-- Names follow the naming standard. naming/api_name_mapping.csv gives the API name of every column.
-- Row number, created and updated columns follow the standard, also where the API table had none.

-- Sign-in and running the API -------------------------------------------------

CREATE TABLE otp_chlng (
    otp_chlng_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_otp_chlng PRIMARY KEY,
    pub_id VARCHAR(36) NOT NULL CONSTRAINT ux_otp_chlng_pub_id UNIQUE,
    prps_cd VARCHAR(20) NOT NULL CONSTRAINT ck_otp_chlng_prps_cd CHECK (prps_cd IN ('REGISTRATION','LOGIN','PASSWORD_RESET','ORDER')),
    usr_id BIGINT CONSTRAINT fk_otp_chlng_usr_id REFERENCES usr (usr_id),
    otp_hash VARCHAR(64) NOT NULL,
    msk_dest_txt VARCHAR(32) NOT NULL,
    pyld_encr_txt TEXT,
    cntxt_hash VARCHAR(64),
    attmpt_cnt INTEGER NOT NULL DEFAULT 0 CONSTRAINT ck_otp_chlng_attmpt_cnt CHECK (attmpt_cnt >= 0),
    expr_ts TIMESTAMPTZ NOT NULL,
    cnsm_ts TIMESTAMPTZ,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_otp_chlng_usr_id_prps_cd ON otp_chlng (usr_id, prps_cd);
CREATE INDEX ix_otp_chlng_expr_ts ON otp_chlng (expr_ts);
COMMENT ON TABLE otp_chlng IS 'One-time codes sent to confirm a registration, a sign-in, a password reset or an order. Only a hash of the code is kept.';
COMMENT ON COLUMN otp_chlng.otp_chlng_id IS 'Unique number that identifies this OTP Challenge row, assigned by the database.';
COMMENT ON COLUMN otp_chlng.pub_id IS 'Random identifier sent to the app to name this code, so the row number is never shown.';
COMMENT ON COLUMN otp_chlng.prps_cd IS 'What the code confirms: a registration, a sign-in, a password reset or an order.';
COMMENT ON COLUMN otp_chlng.usr_id IS 'User the code was sent to. Empty for a registration, and for a reset asked for an unknown account.';
COMMENT ON COLUMN otp_chlng.otp_hash IS 'Keyed one-way hash of the code. The code itself is never stored.';
COMMENT ON COLUMN otp_chlng.msk_dest_txt IS 'Mobile number the code went to, with all but the last 4 digits hidden.';
COMMENT ON COLUMN otp_chlng.pyld_encr_txt IS 'Registration details, encrypted, held until the mobile number is confirmed. Empty for other purposes.';
COMMENT ON COLUMN otp_chlng.cntxt_hash IS 'Hash of the exact order this code confirms, so it cannot be used for a changed order. Empty when it is not for an order.';
COMMENT ON COLUMN otp_chlng.attmpt_cnt IS 'Number of times a code has been entered for this row.';
COMMENT ON COLUMN otp_chlng.expr_ts IS 'When the code stops working.';
COMMENT ON COLUMN otp_chlng.cnsm_ts IS 'When the code was used. Empty until then.';
COMMENT ON COLUMN otp_chlng.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN otp_chlng.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN otp_chlng.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN otp_chlng.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE rt_lmt (
    rt_lmt_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_rt_lmt PRIMARY KEY,
    bckt_txt VARCHAR(128) NOT NULL CONSTRAINT ux_rt_lmt_bckt_txt UNIQUE,
    hit_cnt INTEGER NOT NULL DEFAULT 0 CONSTRAINT ck_rt_lmt_hit_cnt CHECK (hit_cnt >= 0),
    expr_ts TIMESTAMPTZ NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_rt_lmt_expr_ts ON rt_lmt (expr_ts);
COMMENT ON TABLE rt_lmt IS 'Counts of recent requests, shared by all copies of the API, used to slow down repeated attempts such as guessing a code.';
COMMENT ON COLUMN rt_lmt.rt_lmt_id IS 'Unique number that identifies this rate limit row, assigned by the database.';
COMMENT ON COLUMN rt_lmt.bckt_txt IS 'Which limit this counts, its time window and a hash of who is being counted.';
COMMENT ON COLUMN rt_lmt.hit_cnt IS 'Number of requests counted in this window.';
COMMENT ON COLUMN rt_lmt.expr_ts IS 'When the window ends and the row can be removed.';
COMMENT ON COLUMN rt_lmt.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN rt_lmt.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN rt_lmt.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN rt_lmt.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE job_lock (
    job_lock_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_job_lock PRIMARY KEY,
    job_nm VARCHAR(64) NOT NULL CONSTRAINT ux_job_lock_job_nm UNIQUE,
    lock_untl_ts TIMESTAMPTZ NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
COMMENT ON TABLE job_lock IS 'Makes sure only one copy of the API runs a background job at a time.';
COMMENT ON COLUMN job_lock.job_lock_id IS 'Unique number that identifies this job lock row, assigned by the database.';
COMMENT ON COLUMN job_lock.job_nm IS 'Name of the background job.';
COMMENT ON COLUMN job_lock.lock_untl_ts IS 'Until when the job is reserved. After that another copy of the API may run it.';
COMMENT ON COLUMN job_lock.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN job_lock.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN job_lock.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN job_lock.updt_usr_id IS 'User or process that last changed the row.';

-- Exchange, compliance and payouts --------------------------------------------

CREATE TABLE bse_rqst (
    bse_rqst_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_bse_rqst PRIMARY KEY,
    corr_id VARCHAR(40) NOT NULL CONSTRAINT ux_bse_rqst_corr_id UNIQUE,
    svc_nm VARCHAR(32) NOT NULL,
    oper_nm VARCHAR(64) NOT NULL,
    ref_num VARCHAR(64),
    url_txt VARCHAR(255) NOT NULL,
    sts_cd VARCHAR(20) NOT NULL DEFAULT 'SENT' CONSTRAINT ck_bse_rqst_sts_cd CHECK (sts_cd IN ('SENT','OK','FAILED','UNKNOWN')),
    http_sts_num INTEGER,
    rqst_encr_txt TEXT NOT NULL,
    resp_encr_txt TEXT,
    err_txt VARCHAR(255),
    dur_ms_cnt INTEGER,
    fnsh_ts TIMESTAMPTZ,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_bse_rqst_ref_num ON bse_rqst (ref_num);
CREATE INDEX ix_bse_rqst_sts_cd ON bse_rqst (sts_cd);
COMMENT ON TABLE bse_rqst IS 'Every call made to the BSE StAR MF exchange platform, with what was sent and received, kept as evidence if an order is disputed.';
COMMENT ON COLUMN bse_rqst.bse_rqst_id IS 'Unique number that identifies this BSE Request row, assigned by the database.';
COMMENT ON COLUMN bse_rqst.corr_id IS 'Our own identifier for the call, also written to the logs.';
COMMENT ON COLUMN bse_rqst.svc_nm IS 'Part of the platform that was called.';
COMMENT ON COLUMN bse_rqst.oper_nm IS 'Operation that was asked for, such as placing an order.';
COMMENT ON COLUMN bse_rqst.ref_num IS 'Our reference for the order, client or mandate the call was about.';
COMMENT ON COLUMN bse_rqst.url_txt IS 'Address that was called.';
COMMENT ON COLUMN bse_rqst.sts_cd IS 'Result of the call: sent, ok, failed, or unknown when no clear reply came back.';
COMMENT ON COLUMN bse_rqst.http_sts_num IS 'HTTP status number of the reply. Empty if there was no reply.';
COMMENT ON COLUMN bse_rqst.rqst_encr_txt IS 'What was sent, encrypted because it contains personal details.';
COMMENT ON COLUMN bse_rqst.resp_encr_txt IS 'What came back, encrypted. Empty if there was no reply.';
COMMENT ON COLUMN bse_rqst.err_txt IS 'What went wrong. Empty if nothing did.';
COMMENT ON COLUMN bse_rqst.dur_ms_cnt IS 'How long the call took, in milliseconds.';
COMMENT ON COLUMN bse_rqst.fnsh_ts IS 'When the reply came back or the call was given up.';
COMMENT ON COLUMN bse_rqst.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN bse_rqst.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN bse_rqst.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN bse_rqst.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE ivstr_exch_prfl (
    ivstr_exch_prfl_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_ivstr_exch_prfl PRIMARY KEY,
    ivstr_id BIGINT NOT NULL CONSTRAINT ux_ivstr_exch_prfl_ivstr_id UNIQUE CONSTRAINT fk_ivstr_exch_prfl_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    ocptn_cd VARCHAR(20) NOT NULL CONSTRAINT ck_ivstr_exch_prfl_ocptn_cd CHECK (ocptn_cd IN ('BUSINESS','SERVICE','PROFESSIONAL','AGRICULTURE','RETIRED','HOUSEWIFE','STUDENT','OTHER')),
    incm_slab_cd VARCHAR(20) NOT NULL CONSTRAINT ck_ivstr_exch_prfl_incm_slab_cd CHECK (incm_slab_cd IN ('BELOW_1_LAKH','1_TO_5_LAKH','5_TO_10_LAKH','10_TO_25_LAKH','25_LAKH_TO_1_CRORE','ABOVE_1_CRORE')),
    wlth_src_cd VARCHAR(20) NOT NULL CONSTRAINT ck_ivstr_exch_prfl_wlth_src_cd CHECK (wlth_src_cd IN ('SALARY','BUSINESS_INCOME','GIFT','ANCESTRAL_PROPERTY','RENTAL_INCOME','PRIZE_MONEY','ROYALTY','OTHER')),
    pep_sts_cd VARCHAR(10) NOT NULL DEFAULT 'NO' CONSTRAINT ck_ivstr_exch_prfl_pep_sts_cd CHECK (pep_sts_cd IN ('NO','YES','RELATIVE')),
    brth_plc_nm VARCHAR(40) NOT NULL,
    brth_ctry_cd VARCHAR(2) NOT NULL DEFAULT 'IN',
    tax_rsdnc_ctry_cd VARCHAR(2) NOT NULL DEFAULT 'IN',
    addr_line_1_txt VARCHAR(40) NOT NULL,
    addr_line_2_txt VARCHAR(40),
    addr_line_3_txt VARCHAR(40),
    city_nm VARCHAR(35) NOT NULL,
    st_cd VARCHAR(2) NOT NULL,
    pstl_cd VARCHAR(6) NOT NULL,
    ctry_cd VARCHAR(2) NOT NULL DEFAULT 'IN',
    ckyc_num VARCHAR(14),
    fatca_cnfrm_ts TIMESTAMPTZ NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
COMMENT ON TABLE ivstr_exch_prfl IS 'What an exchange platform needs to know about an investor beyond KYC: occupation, income, address and FATCA answers. One row for each investor.';
COMMENT ON COLUMN ivstr_exch_prfl.ivstr_exch_prfl_id IS 'Unique number that identifies this investor exchange profile row, assigned by the database.';
COMMENT ON COLUMN ivstr_exch_prfl.ivstr_id IS 'Investor these answers belong to.';
COMMENT ON COLUMN ivstr_exch_prfl.ocptn_cd IS 'Investor''s occupation.';
COMMENT ON COLUMN ivstr_exch_prfl.incm_slab_cd IS 'Band the investor''s yearly income falls in.';
COMMENT ON COLUMN ivstr_exch_prfl.wlth_src_cd IS 'Where the investor''s money mainly comes from.';
COMMENT ON COLUMN ivstr_exch_prfl.pep_sts_cd IS 'Whether the investor is a politically exposed person (PEP), or related to one.';
COMMENT ON COLUMN ivstr_exch_prfl.brth_plc_nm IS 'Town or city of birth, asked for FATCA.';
COMMENT ON COLUMN ivstr_exch_prfl.brth_ctry_cd IS 'Country of birth, as an ISO 3166 code.';
COMMENT ON COLUMN ivstr_exch_prfl.tax_rsdnc_ctry_cd IS 'Country where the investor pays tax, as an ISO 3166 code.';
COMMENT ON COLUMN ivstr_exch_prfl.addr_line_1_txt IS 'First line of the address, within the exchange''s 40-character limit.';
COMMENT ON COLUMN ivstr_exch_prfl.addr_line_2_txt IS 'Second line of the address.';
COMMENT ON COLUMN ivstr_exch_prfl.addr_line_3_txt IS 'Third line of the address.';
COMMENT ON COLUMN ivstr_exch_prfl.city_nm IS 'City of the address.';
COMMENT ON COLUMN ivstr_exch_prfl.st_cd IS 'Exchange''s 2-letter code for the state.';
COMMENT ON COLUMN ivstr_exch_prfl.pstl_cd IS 'PIN code of the address.';
COMMENT ON COLUMN ivstr_exch_prfl.ctry_cd IS 'Country of the address, as an ISO 3166 code.';
COMMENT ON COLUMN ivstr_exch_prfl.ckyc_num IS 'Investor''s number in the Central KYC registry. Empty if it is not known.';
COMMENT ON COLUMN ivstr_exch_prfl.fatca_cnfrm_ts IS 'When the investor confirmed the FATCA and tax residency answers.';
COMMENT ON COLUMN ivstr_exch_prfl.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN ivstr_exch_prfl.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN ivstr_exch_prfl.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN ivstr_exch_prfl.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE cmplnc_alrt (
    cmplnc_alrt_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_cmplnc_alrt PRIMARY KEY,
    alrt_typ_cd VARCHAR(40) NOT NULL CONSTRAINT ck_cmplnc_alrt_alrt_typ_cd CHECK (alrt_typ_cd IN ('RISK_MISMATCH','CHURN_SWITCH_UNDER_12M','REDEMPTION_POST_BANK_CHANGE','AML_HIGH_VALUE','PARTNER_REGISTRATION_LAPSE','CHANNEL_CONFLICT_ATTEMPT')),
    svrty_cd VARCHAR(20) NOT NULL CONSTRAINT ck_cmplnc_alrt_svrty_cd CHECK (svrty_cd IN ('LOW','MEDIUM','HIGH','CRITICAL')),
    ivstr_id BIGINT CONSTRAINT fk_cmplnc_alrt_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    prtnr_id BIGINT CONSTRAINT fk_cmplnc_alrt_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    ord_line_id BIGINT CONSTRAINT fk_cmplnc_alrt_ord_line_id REFERENCES ord_line (ord_line_id),
    dtl_json JSONB NOT NULL,
    rvw_by_usr_id BIGINT CONSTRAINT fk_cmplnc_alrt_rvw_by_usr_id REFERENCES usr (usr_id),
    rslv_note_txt TEXT,
    sts_cd VARCHAR(20) NOT NULL DEFAULT 'OPEN' CONSTRAINT ck_cmplnc_alrt_sts_cd CHECK (sts_cd IN ('OPEN','INVESTIGATING','RESOLVED','REPORTED_TO_PO')),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_cmplnc_alrt_ivstr_id ON cmplnc_alrt (ivstr_id);
CREATE INDEX ix_cmplnc_alrt_prtnr_id ON cmplnc_alrt (prtnr_id);
CREATE INDEX ix_cmplnc_alrt_ord_line_id ON cmplnc_alrt (ord_line_id);
CREATE INDEX ix_cmplnc_alrt_rvw_by_usr_id ON cmplnc_alrt (rvw_by_usr_id);
COMMENT ON TABLE cmplnc_alrt IS 'Situations that the compliance team must look at, such as an order riskier than the investor''s profile.';
COMMENT ON COLUMN cmplnc_alrt.cmplnc_alrt_id IS 'Unique number that identifies this compliance alert row, assigned by the database.';
COMMENT ON COLUMN cmplnc_alrt.alrt_typ_cd IS 'What was noticed, such as a risk mismatch or a redemption soon after a bank account change.';
COMMENT ON COLUMN cmplnc_alrt.svrty_cd IS 'How serious it is: low, medium, high or critical.';
COMMENT ON COLUMN cmplnc_alrt.ivstr_id IS 'Investor the alert is about. Empty if it is not about one investor.';
COMMENT ON COLUMN cmplnc_alrt.prtnr_id IS 'Distributor the alert is about. Empty if it is not about one.';
COMMENT ON COLUMN cmplnc_alrt.ord_line_id IS 'Order line the alert is about. Empty if it is not about an order.';
COMMENT ON COLUMN cmplnc_alrt.dtl_json IS 'Facts behind the alert. Never PAN, Aadhaar or bank numbers.';
COMMENT ON COLUMN cmplnc_alrt.rvw_by_usr_id IS 'Staff member who reviewed the alert. Empty until someone does.';
COMMENT ON COLUMN cmplnc_alrt.rslv_note_txt IS 'What was decided and why.';
COMMENT ON COLUMN cmplnc_alrt.sts_cd IS 'Progress of the review: open, investigating, resolved or reported to the principal officer.';
COMMENT ON COLUMN cmplnc_alrt.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN cmplnc_alrt.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN cmplnc_alrt.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN cmplnc_alrt.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE prtnr_pyout_stmt (
    prtnr_pyout_stmt_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_prtnr_pyout_stmt PRIMARY KEY,
    prtnr_id BIGINT NOT NULL CONSTRAINT fk_prtnr_pyout_stmt_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    prd_mo_cd VARCHAR(7) NOT NULL CONSTRAINT ck_prtnr_pyout_stmt_prd_mo_cd CHECK (prd_mo_cd ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'),
    gross_comm_amt NUMERIC(18,2) NOT NULL,
    prtnr_shr_pct NUMERIC(8,5) NOT NULL CONSTRAINT ck_prtnr_pyout_stmt_prtnr_shr_pct CHECK (prtnr_shr_pct BETWEEN 0 AND 100),
    calc_pyout_amt NUMERIC(18,2) NOT NULL,
    pltfm_fee_amt NUMERIC(18,2) DEFAULT 0,
    tds_amt NUMERIC(18,2) NOT NULL,
    gst_amt NUMERIC(18,2) DEFAULT 0,
    clwbk_adj_amt NUMERIC(18,2) DEFAULT 0,
    net_disb_amt NUMERIC(18,2) NOT NULL,
    disb_bnk_ref_num VARCHAR(64),
    sts_cd VARCHAR(20) NOT NULL DEFAULT 'CALCULATED' CONSTRAINT ck_prtnr_pyout_stmt_sts_cd CHECK (sts_cd IN ('CALCULATED','DISPUTED','CHECKED','DISBURSED')),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_prtnr_pyout_stmt_prtnr_id_prd_mo_cd ON prtnr_pyout_stmt (prtnr_id, prd_mo_cd);
COMMENT ON TABLE prtnr_pyout_stmt IS 'Monthly statement of what a distributor is paid: their share of the commission, less fees and taxes.';
COMMENT ON COLUMN prtnr_pyout_stmt.prtnr_pyout_stmt_id IS 'Unique number that identifies this partner payout statement row, assigned by the database.';
COMMENT ON COLUMN prtnr_pyout_stmt.prtnr_id IS 'Distributor who is paid.';
COMMENT ON COLUMN prtnr_pyout_stmt.prd_mo_cd IS 'Month the statement covers, written as YYYY-MM.';
COMMENT ON COLUMN prtnr_pyout_stmt.gross_comm_amt IS 'Commission received for the distributor''s investors in the month, in rupees.';
COMMENT ON COLUMN prtnr_pyout_stmt.prtnr_shr_pct IS 'Distributor''s share of that commission.';
COMMENT ON COLUMN prtnr_pyout_stmt.calc_pyout_amt IS 'Distributor''s share in rupees, before deductions.';
COMMENT ON COLUMN prtnr_pyout_stmt.pltfm_fee_amt IS 'Platform fee taken off.';
COMMENT ON COLUMN prtnr_pyout_stmt.tds_amt IS 'Income tax deducted at source (TDS).';
COMMENT ON COLUMN prtnr_pyout_stmt.gst_amt IS 'Goods and services tax (GST).';
COMMENT ON COLUMN prtnr_pyout_stmt.clwbk_adj_amt IS 'Commission taken back by fund houses, for example after an early redemption.';
COMMENT ON COLUMN prtnr_pyout_stmt.net_disb_amt IS 'Amount paid to the distributor after all deductions.';
COMMENT ON COLUMN prtnr_pyout_stmt.disb_bnk_ref_num IS 'Bank''s reference for the payment. Empty until it is paid.';
COMMENT ON COLUMN prtnr_pyout_stmt.sts_cd IS 'Progress of the statement: calculated, disputed, checked or paid.';
COMMENT ON COLUMN prtnr_pyout_stmt.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN prtnr_pyout_stmt.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN prtnr_pyout_stmt.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN prtnr_pyout_stmt.updt_usr_id IS 'User or process that last changed the row.';

-- Risk profile and goal proposals ---------------------------------------------

CREATE TABLE risk_qstnr (
    risk_qstnr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_qstnr PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT ux_risk_qstnr_ver_num UNIQUE,
    sts_cd VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CONSTRAINT ck_risk_qstnr_sts_cd CHECK (sts_cd IN ('DRAFT','ACTIVE','RETIRED')),
    vld_mo_cnt INTEGER NOT NULL CONSTRAINT ck_risk_qstnr_vld_mo_cnt CHECK (vld_mo_cnt > 0),
    note_txt VARCHAR(255),
    apprv_by_nm VARCHAR(255),
    actv_ts TIMESTAMPTZ,
    rtn_rng_pct NUMERIC(8,5),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
COMMENT ON TABLE risk_qstnr IS 'Versions of the risk questionnaire. The questions, scoring and portfolios of a version that has been used are never changed; a change is a new version.';
COMMENT ON COLUMN risk_qstnr.risk_qstnr_id IS 'Unique number that identifies this risk questionnaire row, assigned by the database.';
COMMENT ON COLUMN risk_qstnr.ver_num IS 'Version number, which the other risk tables refer to.';
COMMENT ON COLUMN risk_qstnr.sts_cd IS 'Whether the version is a draft, the one in use, or retired.';
COMMENT ON COLUMN risk_qstnr.vld_mo_cnt IS 'How many months an investor''s result stays valid.';
COMMENT ON COLUMN risk_qstnr.note_txt IS 'What changed in this version.';
COMMENT ON COLUMN risk_qstnr.apprv_by_nm IS 'Name of the person who approved it. Empty until it is approved.';
COMMENT ON COLUMN risk_qstnr.actv_ts IS 'When the version came into use. Empty until then.';
COMMENT ON COLUMN risk_qstnr.rtn_rng_pct IS 'How far above and below the expected return a goal proposal shows. Empty if no range is shown.';
COMMENT ON COLUMN risk_qstnr.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_qstnr.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_qstnr.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_qstnr.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_qstn (
    risk_qstn_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_qstn PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_risk_qstn_ver_num REFERENCES risk_qstnr (ver_num),
    qstn_cd VARCHAR(32) NOT NULL,
    sect_cd VARCHAR(20) NOT NULL CONSTRAINT ck_risk_qstn_sect_cd CHECK (sect_cd IN ('CAPACITY','TOLERANCE','COMPOSURE')),
    pos_num INTEGER NOT NULL,
    en_txt VARCHAR(500) NOT NULL,
    hi_txt VARCHAR(500),
    mr_txt VARCHAR(500),
    pass_min_pnt_cnt INTEGER,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_qstn_ver_num_qstn_cd UNIQUE (ver_num, qstn_cd)
);
COMMENT ON TABLE risk_qstn IS 'Questions of each version of the risk questionnaire.';
COMMENT ON COLUMN risk_qstn.risk_qstn_id IS 'Unique number that identifies this risk question row, assigned by the database.';
COMMENT ON COLUMN risk_qstn.ver_num IS 'Version of the questionnaire the question belongs to.';
COMMENT ON COLUMN risk_qstn.qstn_cd IS 'Short name of the question, such as age. Answers are stored under it.';
COMMENT ON COLUMN risk_qstn.sect_cd IS 'What the question measures: ability to take risk, willingness to take it, or composure when markets fall.';
COMMENT ON COLUMN risk_qstn.pos_num IS 'Place of the question in the list.';
COMMENT ON COLUMN risk_qstn.en_txt IS 'Question in English.';
COMMENT ON COLUMN risk_qstn.hi_txt IS 'Question in Hindi. Empty means English is shown.';
COMMENT ON COLUMN risk_qstn.mr_txt IS 'Question in Marathi. Empty means English is shown.';
COMMENT ON COLUMN risk_qstn.pass_min_pnt_cnt IS 'Points an answer needs to pass, for composure questions. Empty for the others.';
COMMENT ON COLUMN risk_qstn.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_qstn.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_qstn.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_qstn.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_ans_optn (
    risk_ans_optn_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_ans_optn PRIMARY KEY,
    qstn_id BIGINT NOT NULL CONSTRAINT fk_risk_ans_optn_qstn_id REFERENCES risk_qstn (risk_qstn_id),
    optn_num INTEGER NOT NULL,
    pnt_cnt INTEGER NOT NULL,
    en_txt VARCHAR(255) NOT NULL,
    hi_txt VARCHAR(255),
    mr_txt VARCHAR(255),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_ans_optn_qstn_id_optn_num UNIQUE (qstn_id, optn_num)
);
COMMENT ON TABLE risk_ans_optn IS 'Answers an investor can choose for each risk question, with the points each one gives.';
COMMENT ON COLUMN risk_ans_optn.risk_ans_optn_id IS 'Unique number that identifies this risk answer option row, assigned by the database.';
COMMENT ON COLUMN risk_ans_optn.qstn_id IS 'Question the answer belongs to.';
COMMENT ON COLUMN risk_ans_optn.optn_num IS 'Number of the answer within its question.';
COMMENT ON COLUMN risk_ans_optn.pnt_cnt IS 'Points the answer gives.';
COMMENT ON COLUMN risk_ans_optn.en_txt IS 'Answer in English.';
COMMENT ON COLUMN risk_ans_optn.hi_txt IS 'Answer in Hindi. Empty means English is shown.';
COMMENT ON COLUMN risk_ans_optn.mr_txt IS 'Answer in Marathi. Empty means English is shown.';
COMMENT ON COLUMN risk_ans_optn.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_ans_optn.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_ans_optn.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_ans_optn.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_tier_band (
    risk_tier_band_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_tier_band PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_risk_tier_band_ver_num REFERENCES risk_qstnr (ver_num),
    tier_cd VARCHAR(30) NOT NULL CONSTRAINT ck_risk_tier_band_tier_cd CHECK (tier_cd IN ('CONSERVATIVE','MODERATE','MODERATELY_AGGRESSIVE','AGGRESSIVE')),
    min_scr INTEGER NOT NULL,
    max_scr INTEGER NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_tier_band_ver_num_tier_cd UNIQUE (ver_num, tier_cd),
    CONSTRAINT ck_risk_tier_band_max_scr CHECK (max_scr >= min_scr)
);
COMMENT ON TABLE risk_tier_band IS 'Range of scores that puts an investor in each risk tier.';
COMMENT ON COLUMN risk_tier_band.risk_tier_band_id IS 'Unique number that identifies this risk tier band row, assigned by the database.';
COMMENT ON COLUMN risk_tier_band.ver_num IS 'Version of the questionnaire the range belongs to.';
COMMENT ON COLUMN risk_tier_band.tier_cd IS 'Risk tier: conservative, moderate, moderately aggressive or aggressive.';
COMMENT ON COLUMN risk_tier_band.min_scr IS 'Lowest score in the tier.';
COMMENT ON COLUMN risk_tier_band.max_scr IS 'Highest score in the tier.';
COMMENT ON COLUMN risk_tier_band.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_tier_band.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_tier_band.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_tier_band.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_prfl (
    risk_prfl_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_prfl PRIMARY KEY,
    ivstr_id BIGINT NOT NULL CONSTRAINT fk_risk_prfl_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    cpcty_scr INTEGER NOT NULL,
    tlrnc_scr INTEGER NOT NULL,
    risk_scr INTEGER NOT NULL,
    tier_cd VARCHAR(30) NOT NULL CONSTRAINT ck_risk_prfl_tier_cd CHECK (tier_cd IN ('CONSERVATIVE','MODERATE','MODERATELY_AGGRESSIVE','AGGRESSIVE')),
    resp_json JSONB NOT NULL,
    ver_num INTEGER NOT NULL DEFAULT 1 CONSTRAINT fk_risk_prfl_ver_num REFERENCES risk_qstnr (ver_num),
    expr_ts TIMESTAMPTZ NOT NULL,
    cmpsr_scr INTEGER,
    cmpsr_cd VARCHAR(20) CONSTRAINT ck_risk_prfl_cmpsr_cd CHECK (cmpsr_cd IN ('PASSED','NOT_PASSED','UNTESTED')),
    say_do_gap_ind BOOLEAN NOT NULL DEFAULT FALSE,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_risk_prfl_ver_num ON risk_prfl (ver_num);
CREATE INDEX ix_risk_prfl_ivstr_id ON risk_prfl (ivstr_id);
COMMENT ON TABLE risk_prfl IS 'Result of each risk questionnaire an investor has answered. Every result is kept and the newest one counts.';
COMMENT ON COLUMN risk_prfl.risk_prfl_id IS 'Unique number that identifies this risk profile row, assigned by the database.';
COMMENT ON COLUMN risk_prfl.ivstr_id IS 'Investor who answered.';
COMMENT ON COLUMN risk_prfl.cpcty_scr IS 'Points for the ability to take risk, such as age, savings and dependants.';
COMMENT ON COLUMN risk_prfl.tlrnc_scr IS 'Points for the willingness to take risk.';
COMMENT ON COLUMN risk_prfl.risk_scr IS 'Score used to choose the tier.';
COMMENT ON COLUMN risk_prfl.tier_cd IS 'Risk tier the score gives.';
COMMENT ON COLUMN risk_prfl.resp_json IS 'Answer chosen for each question.';
COMMENT ON COLUMN risk_prfl.ver_num IS 'Version of the questionnaire that was answered.';
COMMENT ON COLUMN risk_prfl.expr_ts IS 'When the result stops being valid and the investor must answer again.';
COMMENT ON COLUMN risk_prfl.cmpsr_scr IS 'Points for composure when markets fall. Empty for versions that do not ask about it.';
COMMENT ON COLUMN risk_prfl.cmpsr_cd IS 'Whether the investor passed the composure questions. Empty for versions that do not ask them.';
COMMENT ON COLUMN risk_prfl.say_do_gap_ind IS 'True if what the investor says about risk does not match what they have done in the past.';
COMMENT ON COLUMN risk_prfl.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_prfl.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_prfl.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_prfl.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_mdl_ptfl (
    risk_mdl_ptfl_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_mdl_ptfl PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_risk_mdl_ptfl_ver_num REFERENCES risk_qstnr (ver_num),
    tier_cd VARCHAR(30) NOT NULL CONSTRAINT ck_risk_mdl_ptfl_tier_cd CHECK (tier_cd IN ('CONSERVATIVE','MODERATE','MODERATELY_AGGRESSIVE','AGGRESSIVE')),
    from_yr_cnt INTEGER NOT NULL,
    to_yr_cnt INTEGER,
    ptfl_cd VARCHAR(20) NOT NULL CONSTRAINT ck_risk_mdl_ptfl_ptfl_cd CHECK (ptfl_cd IN ('SHORT_TERM_GOAL','RETIREE','GROWTH_LITE','GROWTH')),
    wthout_cmpsr_ptfl_cd VARCHAR(20) CONSTRAINT ck_risk_mdl_ptfl_wthout_cmpsr_ptfl_cd CHECK (wthout_cmpsr_ptfl_cd IN ('SHORT_TERM_GOAL','RETIREE','GROWTH_LITE','GROWTH')),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_mdl_ptfl_ver_num_tier_cd_from_yr_cnt UNIQUE (ver_num, tier_cd, from_yr_cnt)
);
COMMENT ON TABLE risk_mdl_ptfl IS 'Which model portfolio is proposed for each risk tier and number of years to the goal.';
COMMENT ON COLUMN risk_mdl_ptfl.risk_mdl_ptfl_id IS 'Unique number that identifies this risk model portfolio row, assigned by the database.';
COMMENT ON COLUMN risk_mdl_ptfl.ver_num IS 'Version of the questionnaire the rule belongs to.';
COMMENT ON COLUMN risk_mdl_ptfl.tier_cd IS 'Risk tier the rule is for.';
COMMENT ON COLUMN risk_mdl_ptfl.from_yr_cnt IS 'Shortest number of years to the goal.';
COMMENT ON COLUMN risk_mdl_ptfl.to_yr_cnt IS 'Longest number of years to the goal. Empty means no upper limit.';
COMMENT ON COLUMN risk_mdl_ptfl.ptfl_cd IS 'Model portfolio that is proposed.';
COMMENT ON COLUMN risk_mdl_ptfl.wthout_cmpsr_ptfl_cd IS 'Portfolio proposed instead if the investor did not pass the composure questions. Empty means the same one.';
COMMENT ON COLUMN risk_mdl_ptfl.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_mdl_ptfl.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_mdl_ptfl.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_mdl_ptfl.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_asst_rtn (
    risk_asst_rtn_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_asst_rtn PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_risk_asst_rtn_ver_num REFERENCES risk_qstnr (ver_num),
    asst_cls_cd VARCHAR(20) NOT NULL,
    expct_rtn_pct NUMERIC(8,5) NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_asst_rtn_ver_num_asst_cls_cd UNIQUE (ver_num, asst_cls_cd)
);
COMMENT ON TABLE risk_asst_rtn IS 'Yearly return assumed for each asset class when a goal proposal is worked out. It is an assumption, not a promise.';
COMMENT ON COLUMN risk_asst_rtn.risk_asst_rtn_id IS 'Unique number that identifies this risk asset return row, assigned by the database.';
COMMENT ON COLUMN risk_asst_rtn.ver_num IS 'Version of the questionnaire the assumption belongs to.';
COMMENT ON COLUMN risk_asst_rtn.asst_cls_cd IS 'Asset class, such as equity, debt or gold.';
COMMENT ON COLUMN risk_asst_rtn.expct_rtn_pct IS 'Assumed return in percent a year.';
COMMENT ON COLUMN risk_asst_rtn.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_asst_rtn.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_asst_rtn.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_asst_rtn.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_ptfl_line (
    risk_ptfl_line_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_ptfl_line PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_risk_ptfl_line_ver_num REFERENCES risk_qstnr (ver_num),
    ptfl_cd VARCHAR(20) NOT NULL CONSTRAINT ck_risk_ptfl_line_ptfl_cd CHECK (ptfl_cd IN ('SHORT_TERM_GOAL','RETIREE','GROWTH_LITE','GROWTH')),
    pos_num INTEGER NOT NULL,
    ctgry_nm VARCHAR(60) NOT NULL,
    asst_cls_cd VARCHAR(20) NOT NULL,
    wght_pct NUMERIC(8,5) NOT NULL CONSTRAINT ck_risk_ptfl_line_wght_pct CHECK (wght_pct > 0),
    high_risk_ind BOOLEAN NOT NULL DEFAULT FALSE,
    mid_sml_ind BOOLEAN NOT NULL DEFAULT FALSE,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_ptfl_line_ver_num_ptfl_cd_pos_num UNIQUE (ver_num, ptfl_cd, pos_num)
);
COMMENT ON TABLE risk_ptfl_line IS 'Fund categories in each model portfolio and the share each one gets.';
COMMENT ON COLUMN risk_ptfl_line.risk_ptfl_line_id IS 'Unique number that identifies this risk portfolio line row, assigned by the database.';
COMMENT ON COLUMN risk_ptfl_line.ver_num IS 'Version of the questionnaire the portfolio belongs to.';
COMMENT ON COLUMN risk_ptfl_line.ptfl_cd IS 'Model portfolio the line belongs to.';
COMMENT ON COLUMN risk_ptfl_line.pos_num IS 'Place of the line in the portfolio.';
COMMENT ON COLUMN risk_ptfl_line.ctgry_nm IS 'Fund category, such as Flexi Cap.';
COMMENT ON COLUMN risk_ptfl_line.asst_cls_cd IS 'Asset class of the category.';
COMMENT ON COLUMN risk_ptfl_line.wght_pct IS 'Share of the money that goes into the category. The lines of a portfolio add up to 100.';
COMMENT ON COLUMN risk_ptfl_line.high_risk_ind IS 'True if funds of this category carry a Very High riskometer.';
COMMENT ON COLUMN risk_ptfl_line.mid_sml_ind IS 'True for mid cap and small cap categories.';
COMMENT ON COLUMN risk_ptfl_line.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_ptfl_line.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_ptfl_line.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_ptfl_line.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE risk_rskmtr_lmt (
    risk_rskmtr_lmt_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_risk_rskmtr_lmt PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_risk_rskmtr_lmt_ver_num REFERENCES risk_qstnr (ver_num),
    tier_cd VARCHAR(30) NOT NULL CONSTRAINT ck_risk_rskmtr_lmt_tier_cd CHECK (tier_cd IN ('CONSERVATIVE','MODERATE','MODERATELY_AGGRESSIVE','AGGRESSIVE')),
    cmpsr_pass_ind BOOLEAN NOT NULL,
    high_risk_pct NUMERIC(8,5) NOT NULL CONSTRAINT ck_risk_rskmtr_lmt_high_risk_pct CHECK (high_risk_pct BETWEEN 0 AND 100),
    mid_sml_pct NUMERIC(8,5) NOT NULL CONSTRAINT ck_risk_rskmtr_lmt_mid_sml_pct CHECK (mid_sml_pct BETWEEN 0 AND 100),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_risk_rskmtr_lmt_ver_num_tier_cd_cmpsr_pass_ind UNIQUE (ver_num, tier_cd, cmpsr_pass_ind)
);
COMMENT ON TABLE risk_rskmtr_lmt IS 'Most that an investor in each risk tier may hold in very high risk funds and in mid and small cap funds.';
COMMENT ON COLUMN risk_rskmtr_lmt.risk_rskmtr_lmt_id IS 'Unique number that identifies this risk riskometer limit row, assigned by the database.';
COMMENT ON COLUMN risk_rskmtr_lmt.ver_num IS 'Version of the questionnaire the limit belongs to.';
COMMENT ON COLUMN risk_rskmtr_lmt.tier_cd IS 'Risk tier the limit is for.';
COMMENT ON COLUMN risk_rskmtr_lmt.cmpsr_pass_ind IS 'True for investors who passed the composure questions.';
COMMENT ON COLUMN risk_rskmtr_lmt.high_risk_pct IS 'Highest share allowed in funds with a Very High riskometer.';
COMMENT ON COLUMN risk_rskmtr_lmt.mid_sml_pct IS 'Highest share allowed in mid cap and small cap funds.';
COMMENT ON COLUMN risk_rskmtr_lmt.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN risk_rskmtr_lmt.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN risk_rskmtr_lmt.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN risk_rskmtr_lmt.updt_usr_id IS 'User or process that last changed the row.';

-- Fund scoring and reviews ----------------------------------------------------

CREATE TABLE fnd_scr_ver (
    fnd_scr_ver_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_scr_ver PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT ux_fnd_scr_ver_ver_num UNIQUE,
    sts_cd VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CONSTRAINT ck_fnd_scr_ver_sts_cd CHECK (sts_cd IN ('DRAFT','ACTIVE','RETIRED')),
    min_cvrg_pct NUMERIC(8,5) NOT NULL CONSTRAINT ck_fnd_scr_ver_min_cvrg_pct CHECK (min_cvrg_pct BETWEEN 0 AND 100),
    shlf_size_cnt INTEGER NOT NULL CONSTRAINT ck_fnd_scr_ver_shlf_size_cnt CHECK (shlf_size_cnt > 0),
    min_shlf_scr INTEGER,
    chpst_ter_pct NUMERIC(8,5),
    shlf_vld_mo_cnt INTEGER NOT NULL CONSTRAINT ck_fnd_scr_ver_shlf_vld_mo_cnt CHECK (shlf_vld_mo_cnt > 0),
    fact_max_age_dy_cnt INTEGER NOT NULL CONSTRAINT ck_fnd_scr_ver_fact_max_age_dy_cnt CHECK (fact_max_age_dy_cnt > 0),
    risk_free_amfi_cd VARCHAR(32) NOT NULL,
    note_txt VARCHAR(255),
    apprv_by_nm VARCHAR(255),
    actv_ts TIMESTAMPTZ,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
COMMENT ON TABLE fnd_scr_ver IS 'Versions of the rules used to score funds for the recommended list. A version that has been used is never changed; a change is a new version.';
COMMENT ON COLUMN fnd_scr_ver.fnd_scr_ver_id IS 'Unique number that identifies this fund score version row, assigned by the database.';
COMMENT ON COLUMN fnd_scr_ver.ver_num IS 'Version number, which the other fund score tables refer to.';
COMMENT ON COLUMN fnd_scr_ver.sts_cd IS 'Whether the version is a draft, the one in use, or retired.';
COMMENT ON COLUMN fnd_scr_ver.min_cvrg_pct IS 'Share of the total weight that needs real figures before a fund gets a score.';
COMMENT ON COLUMN fnd_scr_ver.shlf_size_cnt IS 'Most funds that can be recommended in one category.';
COMMENT ON COLUMN fnd_scr_ver.min_shlf_scr IS 'Lowest score a recommended fund may have. Empty for no minimum.';
COMMENT ON COLUMN fnd_scr_ver.chpst_ter_pct IS 'A fund''s cost (TER) must be among the cheapest this percent of its category. Empty for no such rule.';
COMMENT ON COLUMN fnd_scr_ver.shlf_vld_mo_cnt IS 'How many months an approved list of funds lasts.';
COMMENT ON COLUMN fnd_scr_ver.fact_max_age_dy_cnt IS 'Figures older than this many days are not used.';
COMMENT ON COLUMN fnd_scr_ver.risk_free_amfi_cd IS 'AMFI code of the fund whose returns stand for the risk-free rate.';
COMMENT ON COLUMN fnd_scr_ver.note_txt IS 'What changed in this version.';
COMMENT ON COLUMN fnd_scr_ver.apprv_by_nm IS 'Name of the person who approved it. Empty until it is approved.';
COMMENT ON COLUMN fnd_scr_ver.actv_ts IS 'When the version came into use. Empty until then.';
COMMENT ON COLUMN fnd_scr_ver.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_scr_ver.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_scr_ver.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_scr_ver.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE fnd_scr_fctr (
    fnd_scr_fctr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_scr_fctr PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_fnd_scr_fctr_ver_num REFERENCES fnd_scr_ver (ver_num),
    mdl_cd VARCHAR(20) NOT NULL CONSTRAINT ck_fnd_scr_fctr_mdl_cd CHECK (mdl_cd IN ('EQUITY','DEBT')),
    msr_cd VARCHAR(32) NOT NULL,
    wght_pct NUMERIC(8,5) NOT NULL CONSTRAINT ck_fnd_scr_fctr_wght_pct CHECK (wght_pct > 0),
    low_is_bttr_ind BOOLEAN NOT NULL DEFAULT FALSE,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_fnd_scr_fctr_ver_num_mdl_cd_msr_cd UNIQUE (ver_num, mdl_cd, msr_cd)
);
COMMENT ON TABLE fnd_scr_fctr IS 'What makes up a fund''s score and how much each part counts.';
COMMENT ON COLUMN fnd_scr_fctr.fnd_scr_fctr_id IS 'Unique number that identifies this fund score factor row, assigned by the database.';
COMMENT ON COLUMN fnd_scr_fctr.ver_num IS 'Version of the scoring rules.';
COMMENT ON COLUMN fnd_scr_fctr.mdl_cd IS 'Whether the factor is for equity funds or debt funds.';
COMMENT ON COLUMN fnd_scr_fctr.msr_cd IS 'What is measured, such as the Sortino ratio.';
COMMENT ON COLUMN fnd_scr_fctr.wght_pct IS 'How much the factor counts. The weights of a model add up to 100.';
COMMENT ON COLUMN fnd_scr_fctr.low_is_bttr_ind IS 'True if a lower figure is better, as with cost.';
COMMENT ON COLUMN fnd_scr_fctr.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_scr_fctr.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_scr_fctr.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_scr_fctr.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE fnd_scr_fltr (
    fnd_scr_fltr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_scr_fltr PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_fnd_scr_fltr_ver_num REFERENCES fnd_scr_ver (ver_num),
    mdl_cd VARCHAR(20) NOT NULL CONSTRAINT ck_fnd_scr_fltr_mdl_cd CHECK (mdl_cd IN ('EQUITY','DEBT')),
    msr_cd VARCHAR(32) NOT NULL,
    min_val NUMERIC(18,2) NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_fnd_scr_fltr_ver_num_mdl_cd_msr_cd UNIQUE (ver_num, mdl_cd, msr_cd)
);
COMMENT ON TABLE fnd_scr_fltr IS 'Minimums a fund must meet to be recommended. A fund without the figure fails too.';
COMMENT ON COLUMN fnd_scr_fltr.fnd_scr_fltr_id IS 'Unique number that identifies this fund score filter row, assigned by the database.';
COMMENT ON COLUMN fnd_scr_fltr.ver_num IS 'Version of the scoring rules.';
COMMENT ON COLUMN fnd_scr_fltr.mdl_cd IS 'Whether the minimum is for equity funds or debt funds.';
COMMENT ON COLUMN fnd_scr_fltr.msr_cd IS 'What is measured: track record in years, AUM in crore rupees, or manager tenure in years.';
COMMENT ON COLUMN fnd_scr_fltr.min_val IS 'Lowest figure that passes, in the measure''s own unit.';
COMMENT ON COLUMN fnd_scr_fltr.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_scr_fltr.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_scr_fltr.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_scr_fltr.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE fnd_scr_ctgry (
    fnd_scr_ctgry_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_scr_ctgry PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_fnd_scr_ctgry_ver_num REFERENCES fnd_scr_ver (ver_num),
    ctgry_nm VARCHAR(64) NOT NULL,
    mdl_cd VARCHAR(20) NOT NULL CONSTRAINT ck_fnd_scr_ctgry_mdl_cd CHECK (mdl_cd IN ('EQUITY','DEBT')),
    bmrk_json JSONB,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_fnd_scr_ctgry_ver_num_ctgry_nm UNIQUE (ver_num, ctgry_nm)
);
COMMENT ON TABLE fnd_scr_ctgry IS 'SEBI fund categories that are scored, and the benchmark for each. A category that is not listed is not scored.';
COMMENT ON COLUMN fnd_scr_ctgry.fnd_scr_ctgry_id IS 'Unique number that identifies this fund score category row, assigned by the database.';
COMMENT ON COLUMN fnd_scr_ctgry.ver_num IS 'Version of the scoring rules.';
COMMENT ON COLUMN fnd_scr_ctgry.ctgry_nm IS 'AMFI''s name for the category.';
COMMENT ON COLUMN fnd_scr_ctgry.mdl_cd IS 'Whether the category is scored as equity or as debt.';
COMMENT ON COLUMN fnd_scr_ctgry.bmrk_json IS 'Indices in the benchmark and the share of each, adding up to 1. Empty for debt.';
COMMENT ON COLUMN fnd_scr_ctgry.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_scr_ctgry.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_scr_ctgry.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_scr_ctgry.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE fnd_scr_idx (
    fnd_scr_idx_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_scr_idx PRIMARY KEY,
    ver_num INTEGER NOT NULL CONSTRAINT fk_fnd_scr_idx_ver_num REFERENCES fnd_scr_ver (ver_num),
    bmrk_cd VARCHAR(32) NOT NULL,
    stnd_in_amfi_cd VARCHAR(32) NOT NULL,
    stnd_in_fnd_nm VARCHAR(255) NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32),
    CONSTRAINT ux_fnd_scr_idx_ver_num_bmrk_cd UNIQUE (ver_num, bmrk_cd)
);
COMMENT ON TABLE fnd_scr_idx IS 'Index fund whose returns stand in for an index while bmrk_idx_val has no values for that index.';
COMMENT ON COLUMN fnd_scr_idx.fnd_scr_idx_id IS 'Unique number that identifies this fund score index row, assigned by the database.';
COMMENT ON COLUMN fnd_scr_idx.ver_num IS 'Version of the scoring rules.';
COMMENT ON COLUMN fnd_scr_idx.bmrk_cd IS 'Code of the index, as in bmrk_idx_val.';
COMMENT ON COLUMN fnd_scr_idx.stnd_in_amfi_cd IS 'AMFI code of the fund that stands in. It is a Direct plan, so it may not be in mtl_fnd_schm.';
COMMENT ON COLUMN fnd_scr_idx.stnd_in_fnd_nm IS 'Name of the fund that stands in.';
COMMENT ON COLUMN fnd_scr_idx.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_scr_idx.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_scr_idx.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_scr_idx.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE shlf_rvw (
    shlf_rvw_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_shlf_rvw PRIMARY KEY,
    src_nm VARCHAR(255) NOT NULL,
    sts_cd VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CONSTRAINT ck_shlf_rvw_sts_cd CHECK (sts_cd IN ('DRAFT','APPROVED')),
    apprv_by_nm VARCHAR(255),
    apprv_ts TIMESTAMPTZ,
    vld_to_dt DATE,
    rule_ver_num INTEGER CONSTRAINT fk_shlf_rvw_rule_ver_num REFERENCES fnd_scr_ver (ver_num),
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_shlf_rvw_rule_ver_num ON shlf_rvw (rule_ver_num);
COMMENT ON TABLE shlf_rvw IS 'Quarterly reviews of funds. Approving one makes its chosen funds the only ones that may be recommended.';
COMMENT ON COLUMN shlf_rvw.shlf_rvw_id IS 'Unique number that identifies this shelf review row, assigned by the database.';
COMMENT ON COLUMN shlf_rvw.src_nm IS 'File the figures came from.';
COMMENT ON COLUMN shlf_rvw.sts_cd IS 'Whether the review is a draft or approved.';
COMMENT ON COLUMN shlf_rvw.apprv_by_nm IS 'Name of the person who approved it. Empty until it is approved.';
COMMENT ON COLUMN shlf_rvw.apprv_ts IS 'When it was approved. Empty until then.';
COMMENT ON COLUMN shlf_rvw.vld_to_dt IS 'Last day the approved list may be used. Empty until it is approved.';
COMMENT ON COLUMN shlf_rvw.rule_ver_num IS 'Version of the scoring rules that was used. Empty means version 1.';
COMMENT ON COLUMN shlf_rvw.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN shlf_rvw.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN shlf_rvw.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN shlf_rvw.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE fnd_scr (
    fnd_scr_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_scr PRIMARY KEY,
    rvw_id BIGINT NOT NULL CONSTRAINT fk_fnd_scr_rvw_id REFERENCES shlf_rvw (shlf_rvw_id),
    amfi_cd VARCHAR(32),
    fnd_nm VARCHAR(255) NOT NULL,
    ctgry_nm VARCHAR(64) NOT NULL,
    mdl_cd VARCHAR(20) NOT NULL CONSTRAINT ck_fnd_scr_mdl_cd CHECK (mdl_cd IN ('EQUITY','DEBT')),
    msr_json JSONB NOT NULL,
    pctl_json JSONB NOT NULL,
    fail_json JSONB NOT NULL,
    tot_scr NUMERIC(5,2) CONSTRAINT ck_fnd_scr_tot_scr CHECK (tot_scr BETWEEN 0 AND 100),
    ctgry_rank_num INTEGER,
    on_shlf_ind BOOLEAN NOT NULL DEFAULT FALSE,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
CREATE INDEX ix_fnd_scr_rvw_id ON fnd_scr (rvw_id);
COMMENT ON TABLE fnd_scr IS 'Score of every fund in a review, including those that failed, so a decision can be explained later.';
COMMENT ON COLUMN fnd_scr.fnd_scr_id IS 'Unique number that identifies this fund score row, assigned by the database.';
COMMENT ON COLUMN fnd_scr.rvw_id IS 'Review the score belongs to.';
COMMENT ON COLUMN fnd_scr.amfi_cd IS 'AMFI code of the fund. Empty if the fund could not be matched.';
COMMENT ON COLUMN fnd_scr.fnd_nm IS 'Name of the fund, as in the source file.';
COMMENT ON COLUMN fnd_scr.ctgry_nm IS 'AMFI''s name for the fund''s category.';
COMMENT ON COLUMN fnd_scr.mdl_cd IS 'Whether the fund was scored as equity or as debt.';
COMMENT ON COLUMN fnd_scr.msr_json IS 'Figure found for each measure.';
COMMENT ON COLUMN fnd_scr.pctl_json IS 'How the fund compares with its category on each measure, where 100 is the best.';
COMMENT ON COLUMN fnd_scr.fail_json IS 'Minimums the fund did not meet.';
COMMENT ON COLUMN fnd_scr.tot_scr IS 'Total score from 0 to 100. Empty if a figure is missing.';
COMMENT ON COLUMN fnd_scr.ctgry_rank_num IS 'Place among the funds of its category that meet every minimum. Empty if the fund does not.';
COMMENT ON COLUMN fnd_scr.on_shlf_ind IS 'True if the fund was chosen for the recommended list.';
COMMENT ON COLUMN fnd_scr.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_scr.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_scr.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_scr.updt_usr_id IS 'User or process that last changed the row.';

CREATE TABLE fnd_fact (
    fnd_fact_id BIGINT GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_fnd_fact PRIMARY KEY,
    amfi_cd VARCHAR(32) NOT NULL CONSTRAINT ux_fnd_fact_amfi_cd UNIQUE,
    fact_json JSONB NOT NULL,
    src_nm VARCHAR(255) NOT NULL,
    as_of_dt DATE NOT NULL,
    cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    cre_usr_id VARCHAR(32),
    updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updt_usr_id VARCHAR(32)
);
COMMENT ON TABLE fnd_fact IS 'Figures about a fund that no free source publishes, such as how long its manager has been in charge. Loaded from a sheet for now.';
COMMENT ON COLUMN fnd_fact.fnd_fact_id IS 'Unique number that identifies this fund fact row, assigned by the database.';
COMMENT ON COLUMN fnd_fact.amfi_cd IS 'AMFI code of the fund.';
COMMENT ON COLUMN fnd_fact.fact_json IS 'The figures, by name.';
COMMENT ON COLUMN fnd_fact.src_nm IS 'Where the figures came from.';
COMMENT ON COLUMN fnd_fact.as_of_dt IS 'Date the figures are for.';
COMMENT ON COLUMN fnd_fact.cre_ts IS 'When the row was created. Filled in automatically.';
COMMENT ON COLUMN fnd_fact.cre_usr_id IS 'User or process that created the row.';
COMMENT ON COLUMN fnd_fact.updt_ts IS 'When the row was last changed. The application must set it on every change.';
COMMENT ON COLUMN fnd_fact.updt_usr_id IS 'User or process that last changed the row.';

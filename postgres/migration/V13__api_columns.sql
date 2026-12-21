-- V13: columns that the API has and these tables did not. Nothing that existed is renamed or removed.
-- Tables with history get the same columns in <table>_hist, because the history trigger copies every
-- column. History columns have no constraints and are empty for versions saved before this migration.
-- PostgreSQL adds new columns at the end, so in these tables they come after the audit columns.

ALTER TABLE usr
    ADD COLUMN open_id VARCHAR(64) CONSTRAINT ux_usr_open_id UNIQUE,
    ADD COLUMN full_nm VARCHAR(255),
    ADD COLUMN last_lgn_ts TIMESTAMPTZ;
ALTER TABLE usr_hist
    ADD COLUMN open_id VARCHAR(64),
    ADD COLUMN full_nm VARCHAR(255),
    ADD COLUMN last_lgn_ts TIMESTAMPTZ;
COMMENT ON COLUMN usr.open_id IS 'User''s identifier at an outside sign-in service. Empty for users who sign in with a password.';
COMMENT ON COLUMN usr.full_nm IS 'Name shown for the user. For an investor it is filled in once KYC confirms it, as in ivstr_prfl.full_nm.';
COMMENT ON COLUMN usr.last_lgn_ts IS 'When the user last signed in. Empty if they never have.';
COMMENT ON COLUMN usr_hist.open_id IS 'Value before the change. User''s identifier at an outside sign-in service. Empty for users who sign in with a password.';
COMMENT ON COLUMN usr_hist.full_nm IS 'Value before the change. Name shown for the user. For an investor it is filled in once KYC confirms it, as in ivstr_prfl.full_nm.';
COMMENT ON COLUMN usr_hist.last_lgn_ts IS 'Value before the change. When the user last signed in. Empty if they never have.';

ALTER TABLE usr_sess
    ADD COLUMN pub_id VARCHAR(36) CONSTRAINT ux_usr_sess_pub_id UNIQUE,
    ADD COLUMN rvk_rsn_cd VARCHAR(32);
COMMENT ON COLUMN usr_sess.pub_id IS 'Random identifier of the session used inside sign-in tokens, so the row number is never shown.';
COMMENT ON COLUMN usr_sess.rvk_rsn_cd IS 'Why the session was ended early, such as signing out. Empty if it was not.';

ALTER TABLE aud_evnt
    ADD COLUMN actr_role_cd VARCHAR(32),
    ADD COLUMN usr_agnt_txt TEXT,
    ADD COLUMN st_hash VARCHAR(128);
COMMENT ON COLUMN aud_evnt.actr_role_cd IS 'Role the user had when the action took place.';
COMMENT ON COLUMN aud_evnt.usr_agnt_txt IS 'Browser or app that sent the request.';
COMMENT ON COLUMN aud_evnt.st_hash IS 'SHA-256 hash of what was saved by the action, to prove later that it has not been changed.';

ALTER TABLE onbrd_appl
    ADD COLUMN pan_hash VARCHAR(64),
    ADD COLUMN otp_sent_to_txt VARCHAR(32),
    ADD COLUMN otp_attmpt_cnt INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN dtl_encr_txt TEXT,
    ADD COLUMN dcd_ts TIMESTAMPTZ;
ALTER TABLE onbrd_appl_hist
    ADD COLUMN pan_hash VARCHAR(64),
    ADD COLUMN otp_sent_to_txt VARCHAR(32),
    ADD COLUMN otp_attmpt_cnt INTEGER,
    ADD COLUMN dtl_encr_txt TEXT,
    ADD COLUMN dcd_ts TIMESTAMPTZ;
CREATE INDEX ix_onbrd_appl_pan_hash ON onbrd_appl (pan_hash);
COMMENT ON COLUMN onbrd_appl.pan_hash IS 'Keyed one-way hash of the PAN, used to find a PAN that is already in use without decrypting it.';
COMMENT ON COLUMN onbrd_appl.otp_sent_to_txt IS 'Masked mobile number that the Aadhaar code was sent to.';
COMMENT ON COLUMN onbrd_appl.otp_attmpt_cnt IS 'Number of times an Aadhaar code has been entered.';
COMMENT ON COLUMN onbrd_appl.dtl_encr_txt IS 'Identity details returned by the KYC provider, encrypted.';
COMMENT ON COLUMN onbrd_appl.dcd_ts IS 'When KYC was completed or rejected. Empty until then.';
COMMENT ON COLUMN onbrd_appl_hist.pan_hash IS 'Value before the change. Keyed one-way hash of the PAN, used to find a PAN that is already in use without decrypting it.';
COMMENT ON COLUMN onbrd_appl_hist.otp_sent_to_txt IS 'Value before the change. Masked mobile number that the Aadhaar code was sent to.';
COMMENT ON COLUMN onbrd_appl_hist.otp_attmpt_cnt IS 'Value before the change. Number of times an Aadhaar code has been entered.';
COMMENT ON COLUMN onbrd_appl_hist.dtl_encr_txt IS 'Value before the change. Identity details returned by the KYC provider, encrypted.';
COMMENT ON COLUMN onbrd_appl_hist.dcd_ts IS 'Value before the change. When KYC was completed or rejected. Empty until then.';

ALTER TABLE amc_mstr
    ADD COLUMN actv_ind BOOLEAN NOT NULL DEFAULT TRUE;
COMMENT ON COLUMN amc_mstr.actv_ind IS 'True if the fund house is offered in the app.';

ALTER TABLE mtl_fnd_schm
    ADD COLUMN invst_obj_txt TEXT,
    ADD COLUMN dtl_src_cd VARCHAR(64),
    ADD COLUMN dtl_updt_ts TIMESTAMPTZ,
    ADD COLUMN exit_load_json JSONB,
    ADD COLUMN actv_ind BOOLEAN NOT NULL DEFAULT TRUE;
COMMENT ON COLUMN mtl_fnd_schm.invst_obj_txt IS 'What the scheme aims to do, as published by the fund house.';
COMMENT ON COLUMN mtl_fnd_schm.dtl_src_cd IS 'Where the details that are not in AMFI''s file came from. MOCK means the figures are made up.';
COMMENT ON COLUMN mtl_fnd_schm.dtl_updt_ts IS 'When those details were last updated.';
COMMENT ON COLUMN mtl_fnd_schm.exit_load_json IS 'Exit load as data, for calculations. Empty until a provider supplies it.';
COMMENT ON COLUMN mtl_fnd_schm.actv_ind IS 'True if the scheme is offered in the app.';

ALTER TABLE schm_perf_snpsht
    ADD COLUMN metr_json JSONB;
COMMENT ON COLUMN schm_perf_snpsht.metr_json IS 'Returns for each period with how and from which dates each was worked out, as the app shows them.';

ALTER TABLE prtnr_prfl
    ADD COLUMN prtnr_cd VARCHAR(32) CONSTRAINT ux_prtnr_prfl_prtnr_cd UNIQUE,
    ADD COLUMN nism_num VARCHAR(64),
    ADD COLUMN nism_expr_dt DATE,
    ADD COLUMN mdl_typ_cd VARCHAR(20) CONSTRAINT ck_prtnr_prfl_mdl_typ_cd CHECK (mdl_typ_cd IN ('MODEL_A','MODEL_B')),
    ADD COLUMN rvnu_shr_pct NUMERIC(8,5) CONSTRAINT ck_prtnr_prfl_rvnu_shr_pct CHECK (rvnu_shr_pct BETWEEN 0 AND 100),
    ADD COLUMN mo_pltfm_fee_amt NUMERIC(18,2) CONSTRAINT ck_prtnr_prfl_mo_pltfm_fee_amt CHECK (mo_pltfm_fee_amt >= 0),
    ADD COLUMN fndng_prtnr_ind BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN cmplnc_apprv_ts TIMESTAMPTZ;
ALTER TABLE prtnr_prfl_hist
    ADD COLUMN prtnr_cd VARCHAR(32),
    ADD COLUMN nism_num VARCHAR(64),
    ADD COLUMN nism_expr_dt DATE,
    ADD COLUMN mdl_typ_cd VARCHAR(20),
    ADD COLUMN rvnu_shr_pct NUMERIC(8,5),
    ADD COLUMN mo_pltfm_fee_amt NUMERIC(18,2),
    ADD COLUMN fndng_prtnr_ind BOOLEAN,
    ADD COLUMN cmplnc_apprv_ts TIMESTAMPTZ;
COMMENT ON COLUMN prtnr_prfl.prtnr_cd IS 'Our own short code for the distributor.';
COMMENT ON COLUMN prtnr_prfl.nism_num IS 'Number of the distributor''s NISM certificate.';
COMMENT ON COLUMN prtnr_prfl.nism_expr_dt IS 'Date the NISM certificate expires.';
COMMENT ON COLUMN prtnr_prfl.mdl_typ_cd IS 'Business model agreed with the distributor.';
COMMENT ON COLUMN prtnr_prfl.rvnu_shr_pct IS 'Distributor''s share of the commission.';
COMMENT ON COLUMN prtnr_prfl.mo_pltfm_fee_amt IS 'Platform fee the distributor pays each month, in rupees.';
COMMENT ON COLUMN prtnr_prfl.fndng_prtnr_ind IS 'True if the distributor is one of the founding partners.';
COMMENT ON COLUMN prtnr_prfl.cmplnc_apprv_ts IS 'When compliance approved the distributor. Empty until then.';
COMMENT ON COLUMN prtnr_prfl_hist.prtnr_cd IS 'Value before the change. Our own short code for the distributor.';
COMMENT ON COLUMN prtnr_prfl_hist.nism_num IS 'Value before the change. Number of the distributor''s NISM certificate.';
COMMENT ON COLUMN prtnr_prfl_hist.nism_expr_dt IS 'Value before the change. Date the NISM certificate expires.';
COMMENT ON COLUMN prtnr_prfl_hist.mdl_typ_cd IS 'Value before the change. Business model agreed with the distributor.';
COMMENT ON COLUMN prtnr_prfl_hist.rvnu_shr_pct IS 'Value before the change. Distributor''s share of the commission.';
COMMENT ON COLUMN prtnr_prfl_hist.mo_pltfm_fee_amt IS 'Value before the change. Platform fee the distributor pays each month, in rupees.';
COMMENT ON COLUMN prtnr_prfl_hist.fndng_prtnr_ind IS 'Value before the change. True if the distributor is one of the founding partners.';
COMMENT ON COLUMN prtnr_prfl_hist.cmplnc_apprv_ts IS 'Value before the change. When compliance approved the distributor. Empty until then.';

ALTER TABLE ivstr_prfl
    ADD COLUMN chnl_tag_cd VARCHAR(64),
    ADD COLUMN pan_hash VARCHAR(64) CONSTRAINT ux_ivstr_prfl_pan_hash UNIQUE,
    ADD COLUMN kra_sts_cd VARCHAR(20) NOT NULL DEFAULT 'NOT_CHECKED' CONSTRAINT ck_ivstr_prfl_kra_sts_cd CHECK (kra_sts_cd IN ('VALIDATED','REGISTERED','ON_HOLD','REJECTED','NOT_CHECKED')),
    ADD COLUMN pep_ind BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN vuln_ind BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE ivstr_prfl_hist
    ADD COLUMN chnl_tag_cd VARCHAR(64),
    ADD COLUMN pan_hash VARCHAR(64),
    ADD COLUMN kra_sts_cd VARCHAR(20),
    ADD COLUMN pep_ind BOOLEAN,
    ADD COLUMN vuln_ind BOOLEAN;
COMMENT ON COLUMN ivstr_prfl.chnl_tag_cd IS 'How the investor came to us, such as directly or through a distributor.';
COMMENT ON COLUMN ivstr_prfl.pan_hash IS 'Keyed one-way hash of the PAN. Unique, so one PAN cannot have two investor profiles.';
COMMENT ON COLUMN ivstr_prfl.kra_sts_cd IS 'Investor''s status at the KYC registration agency (KRA).';
COMMENT ON COLUMN ivstr_prfl.pep_ind IS 'True if the investor is a politically exposed person (PEP).';
COMMENT ON COLUMN ivstr_prfl.vuln_ind IS 'True if the investor needs extra care, for example because of age.';
COMMENT ON COLUMN ivstr_prfl_hist.chnl_tag_cd IS 'Value before the change. How the investor came to us, such as directly or through a distributor.';
COMMENT ON COLUMN ivstr_prfl_hist.pan_hash IS 'Value before the change. Keyed one-way hash of the PAN. Unique, so one PAN cannot have two investor profiles.';
COMMENT ON COLUMN ivstr_prfl_hist.kra_sts_cd IS 'Value before the change. Investor''s status at the KYC registration agency (KRA).';
COMMENT ON COLUMN ivstr_prfl_hist.pep_ind IS 'Value before the change. True if the investor is a politically exposed person (PEP).';
COMMENT ON COLUMN ivstr_prfl_hist.vuln_ind IS 'Value before the change. True if the investor needs extra care, for example because of age.';

ALTER TABLE goal
    ADD COLUMN yr_cnt INTEGER CONSTRAINT ck_goal_yr_cnt CHECK (yr_cnt > 0);
COMMENT ON COLUMN goal.yr_cnt IS 'Number of years from setting the goal to its target year.';

ALTER TABLE supp_msg
    ADD COLUMN sndr_usr_id BIGINT CONSTRAINT fk_supp_msg_sndr_usr_id REFERENCES usr (usr_id);
CREATE INDEX ix_supp_msg_sndr_usr_id ON supp_msg (sndr_usr_id);
COMMENT ON COLUMN supp_msg.sndr_usr_id IS 'User who wrote the message. Empty for the assistant and for signed-out visitors.';

ALTER TABLE clbk_rqst
    ADD COLUMN slot_txt VARCHAR(120);
COMMENT ON COLUMN clbk_rqst.slot_txt IS 'Time slot in words, as the person saw it when choosing.';

ALTER TABLE cnsnt_rec
    ADD COLUMN usr_agnt_txt TEXT;
COMMENT ON COLUMN cnsnt_rec.usr_agnt_txt IS 'Browser or app used to give the answer.';

ALTER TABLE prvdr_evnt
    ADD COLUMN pyld_encr_txt TEXT;
COMMENT ON COLUMN prvdr_evnt.pyld_encr_txt IS 'Full message from the provider, encrypted because it may contain personal details. pyld_json is then left as {}.';

ALTER TABLE bnk_acct
    ADD COLUMN acct_hash VARCHAR(64),
    ADD COLUMN exch_sync_ts TIMESTAMPTZ;
ALTER TABLE bnk_acct_hist
    ADD COLUMN acct_hash VARCHAR(64),
    ADD COLUMN exch_sync_ts TIMESTAMPTZ;
CREATE UNIQUE INDEX ux_bnk_acct_ivstr_id_acct_hash ON bnk_acct (ivstr_id, acct_hash);
COMMENT ON COLUMN bnk_acct.acct_hash IS 'Keyed one-way hash of the IFSC and account number, so an investor cannot add the same account twice.';
COMMENT ON COLUMN bnk_acct.exch_sync_ts IS 'When the account was last sent to the exchange platform. Empty if it has not been.';
COMMENT ON COLUMN bnk_acct_hist.acct_hash IS 'Value before the change. Keyed one-way hash of the IFSC and account number, so an investor cannot add the same account twice.';
COMMENT ON COLUMN bnk_acct_hist.exch_sync_ts IS 'Value before the change. When the account was last sent to the exchange platform. Empty if it has not been.';

ALTER TABLE mndt
    ADD COLUMN auth_url_txt VARCHAR(1024);
ALTER TABLE mndt_hist
    ADD COLUMN auth_url_txt VARCHAR(1024);
COMMENT ON COLUMN mndt.auth_url_txt IS 'Page where the investor approves the mandate. Empty once it is not needed.';
COMMENT ON COLUMN mndt_hist.auth_url_txt IS 'Value before the change. Page where the investor approves the mandate. Empty once it is not needed.';

ALTER TABLE nmne
    ADD COLUMN grdn_pan_last_4_num VARCHAR(4),
    ADD COLUMN pan_last_4_num VARCHAR(4),
    ADD COLUMN rmv_ts TIMESTAMPTZ;
ALTER TABLE nmne_hist
    ADD COLUMN grdn_pan_last_4_num VARCHAR(4),
    ADD COLUMN pan_last_4_num VARCHAR(4),
    ADD COLUMN rmv_ts TIMESTAMPTZ;
-- A replaced nominee stays in the table with rmv_ts set, so these two rules now look at current rows only.
DROP INDEX ux_nmne_ivstr_id_folio_id_nmne_seq_num;
DROP INDEX ux_nmne_ivstr_id_folio_id;
CREATE UNIQUE INDEX ux_nmne_ivstr_id_folio_id_nmne_seq_num ON nmne (ivstr_id, folio_id, nmne_seq_num) NULLS NOT DISTINCT
    WHERE NOT opt_out_ind AND rmv_ts IS NULL;
CREATE UNIQUE INDEX ux_nmne_ivstr_id_folio_id ON nmne (ivstr_id, folio_id) NULLS NOT DISTINCT
    WHERE opt_out_ind AND rmv_ts IS NULL;
COMMENT ON COLUMN nmne.grdn_pan_last_4_num IS 'Last 4 characters of the guardian''s PAN.';
COMMENT ON COLUMN nmne.pan_last_4_num IS 'Last 4 characters of the nominee''s PAN, for display.';
COMMENT ON COLUMN nmne.rmv_ts IS 'When the nominee was replaced. Empty for a current nominee.';
COMMENT ON COLUMN nmne_hist.grdn_pan_last_4_num IS 'Value before the change. Last 4 characters of the guardian''s PAN.';
COMMENT ON COLUMN nmne_hist.pan_last_4_num IS 'Value before the change. Last 4 characters of the nominee''s PAN, for display.';
COMMENT ON COLUMN nmne_hist.rmv_ts IS 'Value before the change. When the nominee was replaced. Empty for a current nominee.';

ALTER TABLE ord
    ADD COLUMN frst_dbt_dt DATE,
    ADD COLUMN expct_pyout_dt DATE,
    ADD COLUMN otp_chlng_id BIGINT CONSTRAINT ux_ord_otp_chlng_id UNIQUE CONSTRAINT fk_ord_otp_chlng_id REFERENCES otp_chlng (otp_chlng_id),
    ADD COLUMN rqst_hash VARCHAR(64);
ALTER TABLE ord_hist
    ADD COLUMN frst_dbt_dt DATE,
    ADD COLUMN expct_pyout_dt DATE,
    ADD COLUMN otp_chlng_id BIGINT,
    ADD COLUMN rqst_hash VARCHAR(64);
COMMENT ON COLUMN ord.frst_dbt_dt IS 'Date money is first taken for the order. Empty for a redemption.';
COMMENT ON COLUMN ord.expct_pyout_dt IS 'Date a redemption should reach the bank account. Empty for other orders.';
COMMENT ON COLUMN ord.otp_chlng_id IS 'Code that confirmed the order. One code confirms one order.';
COMMENT ON COLUMN ord.rqst_hash IS 'Hash of the order''s contents, so a repeated request with different contents is refused.';
COMMENT ON COLUMN ord_hist.frst_dbt_dt IS 'Value before the change. Date money is first taken for the order. Empty for a redemption.';
COMMENT ON COLUMN ord_hist.expct_pyout_dt IS 'Value before the change. Date a redemption should reach the bank account. Empty for other orders.';
COMMENT ON COLUMN ord_hist.otp_chlng_id IS 'Value before the change. Code that confirmed the order. One code confirms one order.';
COMMENT ON COLUMN ord_hist.rqst_hash IS 'Value before the change. Hash of the order''s contents, so a repeated request with different contents is refused.';

ALTER TABLE ord_line
    ADD COLUMN ord_line_ref_num VARCHAR(64) CONSTRAINT ux_ord_line_ord_line_ref_num UNIQUE,
    ADD COLUMN auth_url_txt VARCHAR(512),
    ADD COLUMN apprv_sts_cd VARCHAR(20) CONSTRAINT ck_ord_line_apprv_sts_cd CHECK (apprv_sts_cd IN ('PENDING_APPROVAL','APPROVED','REJECTED','EXPIRED')),
    ADD COLUMN apprv_ts TIMESTAMPTZ,
    ADD COLUMN apprv_chnl_cd VARCHAR(20) CONSTRAINT ck_ord_line_apprv_chnl_cd CHECK (apprv_chnl_cd IN ('WHATSAPP_OTP','SMS_OTP','APP_BIOMETRIC')),
    ADD COLUMN suit_sts_cd VARCHAR(30) CONSTRAINT ck_ord_line_suit_sts_cd CHECK (suit_sts_cd IN ('PASSED','OVERRIDDEN_WITH_CONSENT','BLOCKED','NOT_ASSESSED')),
    ADD COLUMN allot_amt NUMERIC(18,2);
ALTER TABLE ord_line_hist
    ADD COLUMN ord_line_ref_num VARCHAR(64),
    ADD COLUMN auth_url_txt VARCHAR(512),
    ADD COLUMN apprv_sts_cd VARCHAR(20),
    ADD COLUMN apprv_ts TIMESTAMPTZ,
    ADD COLUMN apprv_chnl_cd VARCHAR(20),
    ADD COLUMN suit_sts_cd VARCHAR(30),
    ADD COLUMN allot_amt NUMERIC(18,2);
COMMENT ON COLUMN ord_line.ord_line_ref_num IS 'Our own order number for this line, sent to the exchange platform.';
COMMENT ON COLUMN ord_line.auth_url_txt IS 'Page where the investor approves the order. Empty if none is needed.';
COMMENT ON COLUMN ord_line.apprv_sts_cd IS 'Whether the investor has approved this line.';
COMMENT ON COLUMN ord_line.apprv_ts IS 'When the investor approved it. Empty until then.';
COMMENT ON COLUMN ord_line.apprv_chnl_cd IS 'How the investor approved it.';
COMMENT ON COLUMN ord_line.suit_sts_cd IS 'Whether the scheme suits the investor''s risk profile.';
COMMENT ON COLUMN ord_line.allot_amt IS 'Amount the units were allotted for, in rupees. Empty until allotment.';
COMMENT ON COLUMN ord_line_hist.ord_line_ref_num IS 'Value before the change. Our own order number for this line, sent to the exchange platform.';
COMMENT ON COLUMN ord_line_hist.auth_url_txt IS 'Value before the change. Page where the investor approves the order. Empty if none is needed.';
COMMENT ON COLUMN ord_line_hist.apprv_sts_cd IS 'Value before the change. Whether the investor has approved this line.';
COMMENT ON COLUMN ord_line_hist.apprv_ts IS 'Value before the change. When the investor approved it. Empty until then.';
COMMENT ON COLUMN ord_line_hist.apprv_chnl_cd IS 'Value before the change. How the investor approved it.';
COMMENT ON COLUMN ord_line_hist.suit_sts_cd IS 'Value before the change. Whether the scheme suits the investor''s risk profile.';
COMMENT ON COLUMN ord_line_hist.allot_amt IS 'Value before the change. Amount the units were allotted for, in rupees. Empty until allotment.';

ALTER TABLE sip_plan
    ADD COLUMN plan_typ_cd VARCHAR(10) NOT NULL DEFAULT 'SIP' CONSTRAINT ck_sip_plan_plan_typ_cd CHECK (plan_typ_cd IN ('SIP','STP','SWP')),
    ADD COLUMN prtnr_id BIGINT CONSTRAINT fk_sip_plan_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id),
    ADD COLUMN tgt_schm_id BIGINT CONSTRAINT fk_sip_plan_tgt_schm_id REFERENCES mtl_fnd_schm (mtl_fnd_schm_id),
    ADD COLUMN freq_cd VARCHAR(20) NOT NULL DEFAULT 'MONTHLY' CONSTRAINT ck_sip_plan_freq_cd CHECK (freq_cd IN ('MONTHLY','QUARTERLY')),
    ADD COLUMN stop_ts TIMESTAMPTZ,
    ADD COLUMN stop_rsn_txt VARCHAR(255);
ALTER TABLE sip_plan_hist
    ADD COLUMN plan_typ_cd VARCHAR(10),
    ADD COLUMN prtnr_id BIGINT,
    ADD COLUMN tgt_schm_id BIGINT,
    ADD COLUMN freq_cd VARCHAR(20),
    ADD COLUMN stop_ts TIMESTAMPTZ,
    ADD COLUMN stop_rsn_txt VARCHAR(255);
CREATE INDEX ix_sip_plan_prtnr_id ON sip_plan (prtnr_id);
CREATE INDEX ix_sip_plan_tgt_schm_id ON sip_plan (tgt_schm_id);
COMMENT ON COLUMN sip_plan.plan_typ_cd IS 'Kind of plan: SIP (invest regularly), STP (move between schemes) or SWP (withdraw regularly).';
COMMENT ON COLUMN sip_plan.prtnr_id IS 'Distributor who gets the commission for this plan. Empty if there is none.';
COMMENT ON COLUMN sip_plan.tgt_schm_id IS 'Scheme the money moves to, for an STP. Empty for other plans.';
COMMENT ON COLUMN sip_plan.freq_cd IS 'How often an instalment falls due.';
COMMENT ON COLUMN sip_plan.stop_ts IS 'When the investor stopped the plan. Empty if it is not stopped.';
COMMENT ON COLUMN sip_plan.stop_rsn_txt IS 'Reason the investor gave for stopping.';
COMMENT ON COLUMN sip_plan_hist.plan_typ_cd IS 'Value before the change. Kind of plan: SIP (invest regularly), STP (move between schemes) or SWP (withdraw regularly).';
COMMENT ON COLUMN sip_plan_hist.prtnr_id IS 'Value before the change. Distributor who gets the commission for this plan. Empty if there is none.';
COMMENT ON COLUMN sip_plan_hist.tgt_schm_id IS 'Value before the change. Scheme the money moves to, for an STP. Empty for other plans.';
COMMENT ON COLUMN sip_plan_hist.freq_cd IS 'Value before the change. How often an instalment falls due.';
COMMENT ON COLUMN sip_plan_hist.stop_ts IS 'Value before the change. When the investor stopped the plan. Empty if it is not stopped.';
COMMENT ON COLUMN sip_plan_hist.stop_rsn_txt IS 'Value before the change. Reason the investor gave for stopping.';

ALTER TABLE sip_instl
    ADD COLUMN instl_ref_num VARCHAR(64) CONSTRAINT ux_sip_instl_instl_ref_num UNIQUE,
    ADD COLUMN exch_ref_num VARCHAR(64);
ALTER TABLE sip_instl_hist
    ADD COLUMN instl_ref_num VARCHAR(64),
    ADD COLUMN exch_ref_num VARCHAR(64);
COMMENT ON COLUMN sip_instl.instl_ref_num IS 'Our own order number for the instalment, sent to the exchange platform.';
COMMENT ON COLUMN sip_instl.exch_ref_num IS 'Exchange platform''s number for the instalment. Empty until it accepts it.';
COMMENT ON COLUMN sip_instl_hist.instl_ref_num IS 'Value before the change. Our own order number for the instalment, sent to the exchange platform.';
COMMENT ON COLUMN sip_instl_hist.exch_ref_num IS 'Value before the change. Exchange platform''s number for the instalment. Empty until it accepts it.';

ALTER TABLE pymt
    ADD COLUMN ref_num VARCHAR(64) CONSTRAINT ux_pymt_ref_num UNIQUE,
    ADD COLUMN ivstr_id BIGINT CONSTRAINT fk_pymt_ivstr_id REFERENCES ivstr_prfl (ivstr_prfl_id),
    ADD COLUMN pymt_url_txt VARCHAR(1024),
    ADD COLUMN fail_rsn_txt VARCHAR(500);
ALTER TABLE pymt_hist
    ADD COLUMN ref_num VARCHAR(64),
    ADD COLUMN ivstr_id BIGINT,
    ADD COLUMN pymt_url_txt VARCHAR(1024),
    ADD COLUMN fail_rsn_txt VARCHAR(500);
CREATE INDEX ix_pymt_ivstr_id ON pymt (ivstr_id);
COMMENT ON COLUMN pymt.ref_num IS 'Our own reference for the payment.';
COMMENT ON COLUMN pymt.ivstr_id IS 'Investor who pays.';
COMMENT ON COLUMN pymt.pymt_url_txt IS 'Page where the investor pays. Empty if none is needed.';
COMMENT ON COLUMN pymt.fail_rsn_txt IS 'Why the payment failed. Empty if it did not.';
COMMENT ON COLUMN pymt_hist.ref_num IS 'Value before the change. Our own reference for the payment.';
COMMENT ON COLUMN pymt_hist.ivstr_id IS 'Value before the change. Investor who pays.';
COMMENT ON COLUMN pymt_hist.pymt_url_txt IS 'Value before the change. Page where the investor pays. Empty if none is needed.';
COMMENT ON COLUMN pymt_hist.fail_rsn_txt IS 'Value before the change. Why the payment failed. Empty if it did not.';

ALTER TABLE folio
    ADD COLUMN prtnr_id BIGINT CONSTRAINT fk_folio_prtnr_id REFERENCES prtnr_prfl (prtnr_prfl_id);
ALTER TABLE folio_hist
    ADD COLUMN prtnr_id BIGINT;
CREATE INDEX ix_folio_prtnr_id ON folio (prtnr_id);
COMMENT ON COLUMN folio.prtnr_id IS 'Distributor recorded on the folio. Empty if there is none.';
COMMENT ON COLUMN folio_hist.prtnr_id IS 'Value before the change. Distributor recorded on the folio. Empty if there is none.';

ALTER TABLE txn
    ADD COLUMN sip_instl_id BIGINT CONSTRAINT fk_txn_sip_instl_id REFERENCES sip_instl (sip_instl_id),
    ADD COLUMN goal_id BIGINT CONSTRAINT fk_txn_goal_id REFERENCES goal (goal_id);
ALTER TABLE txn_hist
    ADD COLUMN sip_instl_id BIGINT,
    ADD COLUMN goal_id BIGINT;
CREATE INDEX ix_txn_sip_instl_id ON txn (sip_instl_id);
CREATE INDEX ix_txn_goal_id ON txn (goal_id);
COMMENT ON COLUMN txn.sip_instl_id IS 'SIP instalment that led to the transaction. Empty if it did not come from a SIP.';
COMMENT ON COLUMN txn.goal_id IS 'Goal the money was invested for. Empty if there is none.';
COMMENT ON COLUMN txn_hist.sip_instl_id IS 'Value before the change. SIP instalment that led to the transaction. Empty if it did not come from a SIP.';
COMMENT ON COLUMN txn_hist.goal_id IS 'Value before the change. Goal the money was invested for. Empty if there is none.';

ALTER TABLE hldg
    ADD COLUMN mkt_val_amt NUMERIC(18,2) CONSTRAINT ck_hldg_mkt_val_amt CHECK (mkt_val_amt >= 0),
    ADD COLUMN last_nav_amt NUMERIC(18,6),
    ADD COLUMN last_sync_ts TIMESTAMPTZ;
COMMENT ON COLUMN hldg.mkt_val_amt IS 'Value of the units at the last NAV, in rupees.';
COMMENT ON COLUMN hldg.last_nav_amt IS 'NAV used for that value.';
COMMENT ON COLUMN hldg.last_sync_ts IS 'When the holding was last worked out.';

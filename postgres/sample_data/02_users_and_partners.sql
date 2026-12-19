-- 02: users, sign-in, distributors, investors, family, consents and audit events.
-- People are fictional. Emails use example.com, and no password works: the hashes are placeholders.
--
-- usr_id  Who                       Role
--   1     Demo administrator        ADMIN
--   2     Neha (operations)         OPERATIONS
--   3     Asha Kulkarni             ADVISOR (distributor)
--   4     Ravi Menon                ADVISOR (distributor)
--   5     Priya Sharma              INVESTOR, KYC done, SIPs and holdings
--   6     Arjun Sharma              INVESTOR, Priya's husband, joint holder
--   7     Meera Iyer                INVESTOR, Priya's mother
--   8     Karan Mehta               INVESTOR, KYC under review

INSERT INTO usr (usr_id, usr_nm, email_addr, mob_num, sts_cd, role_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 'admin.demo',        'admin.demo@example.com',     '+919000000001', 'ACTIVE',               'ADMIN'),
 (2, 'neha.ops',          'neha.ops@example.com',       '+919000000002', 'ACTIVE',               'OPERATIONS'),
 (3, 'asha.kulkarni',     'asha.kulkarni@example.com',  '+919000000003', 'ACTIVE',               'ADVISOR'),
 (4, 'ravi.menon',        'ravi.menon@example.com',     '+919000000004', 'ACTIVE',               'ADVISOR'),
 (5, 'priya.sharma',      'priya.sharma@example.com',   '+919000000005', 'ACTIVE',               'INVESTOR'),
 (6, 'arjun.sharma',      'arjun.sharma@example.com',   '+919000000006', 'ACTIVE',               'INVESTOR'),
 (7, 'meera.iyer',        'meera.iyer@example.com',     '+919000000007', 'ACTIVE',               'INVESTOR'),
 (8, 'karan.mehta',       'karan.mehta@example.com',    '+919000000008', 'PENDING_VERIFICATION', 'INVESTOR');

INSERT INTO usr_cred (usr_id, pwd_hash, pwd_chg_ts)
SELECT usr_id, '$2b$12$SAMPLE.PLACEHOLDER.HASH.NO.PASSWORD.MATCHES.THIS.VALUE', '2026-06-01 10:00+05:30' FROM usr;

INSERT INTO usr_sess (usr_sess_id, usr_id, ip_addr, usr_agnt_txt, last_seen_ts, expr_ts, rvk_ts) OVERRIDING SYSTEM VALUE VALUES
 (1, 5, '203.0.113.10', 'SurgamApp/1.0 (Android 15; Pixel 8)', '2026-12-18 20:15+05:30', '2027-01-17 20:00+05:30', NULL),
 (2, 3, '198.51.100.7', 'Mozilla/5.0 (Windows NT 10.0) Chrome/131', '2026-12-16 18:40+05:30', '2027-01-15 09:00+05:30', '2026-12-16 18:45+05:30');

-- Token 1 was used once and replaced by token 2.
INSERT INTO rfrsh_tkn (rfrsh_tkn_id, sess_id, tkn_hash, rplc_tkn_id, expr_ts, used_ts, rvk_ts) OVERRIDING SYSTEM VALUE VALUES
 (2, 1, encode(sha256('sample refresh token 2'), 'hex'), NULL, '2027-01-17 20:00+05:30', NULL, NULL),
 (1, 1, encode(sha256('sample refresh token 1'), 'hex'), 2,    '2027-01-10 09:00+05:30', '2026-12-11 09:05+05:30', NULL);

-- Distributors ----------------------------------------------------------------
INSERT INTO prtnr_prfl (prtnr_prfl_id, usr_id, dspl_nm, arn_num, arn_expr_dt, euin_num, phn_num, sts_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 3, 'Asha Kulkarni Investments',          'ARN-990001', '2028-03-31', 'E990011', '+912040000001', 'ACTIVE'),
 (2, 4, 'Ravi Menon Mutual Fund Distribution','ARN-990002', '2027-06-30', 'E990021', '+914440000002', 'ACTIVE');

INSERT INTO schm_rcmnd (schm_id, prtnr_id, note_txt, core_pick_ind, sort_seq_num, vld_from_dt, vld_to_dt) VALUES
 (1, NULL, 'Core large cap holding for long-term goals.', TRUE,  1, '2026-10-01', NULL),
 (3, 1,    'Suits investors who can stay invested for 5 years or more.', FALSE, 2, '2026-10-01', NULL),
 (4, 2,    'For an emergency fund or money needed within a year.', FALSE, 3, '2026-11-01', '2027-03-31');

INSERT INTO schm_comm_rt (schm_id, trl_pct, eff_from_dt, eff_to_dt) VALUES
 (1, 0.95000, '2025-04-01', '2026-03-31'),
 (1, 0.90000, '2026-04-01', NULL),
 (2, 1.00000, '2026-04-01', NULL),
 (3, 0.95000, '2026-04-01', NULL),
 (4, 0.05000, '2026-04-01', NULL),
 (5, 1.05000, '2026-04-01', NULL);

-- Investors (Karan's details stay empty until KYC is verified) ----------------
INSERT INTO ivstr_prfl (ivstr_prfl_id, usr_id, full_nm, brth_dt, gndr_cd, tax_sts_cd, prtnr_id, nxt_rvw_dt, lang_cd, theme_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 5, 'Priya Sharma', '1990-05-14', 'FEMALE', 'RESIDENT_INDIVIDUAL', 1,    '2027-01-15', 'en', 'light'),
 (2, 6, 'Arjun Sharma', '1988-11-02', 'MALE',   'RESIDENT_INDIVIDUAL', 1,    '2027-01-15', 'en', 'dark'),
 (3, 7, 'Meera Iyer',   '1960-03-20', 'FEMALE', 'RESIDENT_INDIVIDUAL', 2,    '2027-02-01', 'en', 'rose'),
 (4, 8, NULL,           NULL,         NULL,     NULL,                  NULL, NULL,         'hi', 'light');

INSERT INTO fmly_grp (fmly_grp_id, fmly_grp_nm, prm_ivstr_id) OVERRIDING SYSTEM VALUE VALUES
 (1, 'Sharma family', 1);

INSERT INTO fmly_grp_mbr (fmly_grp_id, ivstr_id, dspl_nm, rltn_cd, accs_sts_cd) VALUES
 (1, 1, 'Priya', 'SELF',   'GRANTED'),
 (1, 2, 'Arjun', 'SPOUSE', 'GRANTED'),
 (1, 3, 'Meera', 'MOTHER', 'INVITED');

-- Consents: Priya gave and later withdrew marketing consent, so it has two rows.
INSERT INTO cnsnt_rec (usr_id, prps_cd, txt_ver_cd, gvn_ind, ip_addr, gvn_ts, wthdr_ts, cre_ts) VALUES
 (5, 'KYC_DATA_PROCESSING', 'KYC-v1', TRUE,  '203.0.113.10', '2026-06-01 10:02+05:30', NULL,                     '2026-06-01 10:02+05:30'),
 (5, 'MARKETING',           'MKT-v1', TRUE,  '203.0.113.10', '2026-06-01 10:03+05:30', NULL,                     '2026-06-01 10:03+05:30'),
 (5, 'MARKETING',           'MKT-v1', FALSE, '203.0.113.10', NULL,                     '2026-11-20 08:15+05:30', '2026-11-20 08:15+05:30'),
 (6, 'KYC_DATA_PROCESSING', 'KYC-v1', TRUE,  '203.0.113.11', '2026-06-03 19:20+05:30', NULL,                     '2026-06-03 19:20+05:30'),
 (8, 'KYC_DATA_PROCESSING', 'KYC-v1', TRUE,  '203.0.113.25', '2026-12-17 11:40+05:30', NULL,                     '2026-12-17 11:40+05:30');

INSERT INTO aud_evnt (usr_id, evnt_typ_cd, otcm_cd, enty_typ_cd, enty_id, ip_addr, dtl_json, cre_ts) VALUES
 (5, 'SIGN_IN',            'SUCCESS', NULL,       NULL, '203.0.113.10', '{"method": "OTP"}',                     '2026-12-18 20:10+05:30'),
 (8, 'SIGN_IN',            'FAILURE', NULL,       NULL, '203.0.113.25', '{"reason": "WRONG_OTP"}',               '2026-12-17 11:30+05:30'),
 (5, 'ORDER_PLACED',       'SUCCESS', 'ORDER',    1,    '203.0.113.10', '{"order_type": "SIP"}',                 '2026-07-01 10:05+05:30'),
 (5, 'BANK_ACCOUNT_ADDED', 'SUCCESS', 'BANK_ACCOUNT', 2, '203.0.113.10', '{"verification": "PENNY_DROP"}',        '2026-06-20 12:00+05:30'),
 (2, 'KYC_APPROVED',       'SUCCESS', 'ONBOARDING_APPLICATION', 1, '198.51.100.20', '{}',                         '2026-06-02 15:30+05:30');

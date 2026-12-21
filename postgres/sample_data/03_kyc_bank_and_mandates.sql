-- 03: KYC applications, KYC files, provider callbacks, bank accounts, mandates and client codes.
-- PANs, Aadhaar digits and account numbers are fictional. "Encrypted" values are placeholders.

INSERT INTO onbrd_appl (onbrd_appl_id, usr_id, appl_ref_num, sts_cd, full_nm, brth_dt, gndr_cd, addr_line_1_txt,
    addr_line_2_txt, city_nm, st_nm, pstl_cd, tax_sts_cd, pan_encr_txt, pan_last_4_num, sbmt_ts, kyc_sts_cd,
    adhr_last_4_num, dtl_src_cd, prvdr_sess_ref_num, rej_rsn_txt) OVERRIDING SYSTEM VALUE VALUES
 (1, 5, 'KYC-2026-000001', 'APPROVED',  'Priya Sharma', '1990-05-14', 'FEMALE', 'Flat 12, Demo Residency', 'Baner Road',
    'Pune', 'Maharashtra', '411045', 'RESIDENT_INDIVIDUAL', 'SAMPLE-ENCRYPTED-PAN-0001', '234F', '2026-06-01 10:20+05:30',
    'COMPLETED', '4821', 'KRA', 'DEMO-KYC-SESSION-0001', NULL),
 (2, 6, 'KYC-2026-000002', 'APPROVED',  'Arjun Sharma', '1988-11-02', 'MALE',   'Flat 12, Demo Residency', 'Baner Road',
    'Pune', 'Maharashtra', '411045', 'RESIDENT_INDIVIDUAL', 'SAMPLE-ENCRYPTED-PAN-0002', '567K', '2026-06-03 19:30+05:30',
    'COMPLETED', '7314', 'KRA', 'DEMO-KYC-SESSION-0002', NULL),
 (3, 7, 'KYC-2026-000003', 'APPROVED',  'Meera Iyer',   '1960-03-20', 'FEMALE', '4, Demo Gardens', 'TTK Road',
    'Chennai', 'Tamil Nadu', '600018', 'RESIDENT_INDIVIDUAL', 'SAMPLE-ENCRYPTED-PAN-0003', '890L', '2026-07-10 11:00+05:30',
    'COMPLETED', '1590', 'DIGILOCKER', 'DEMO-KYC-SESSION-0003', NULL),
 (4, 8, 'KYC-2026-000004', 'SUBMITTED', 'Karan Mehta',  '1995-08-09', 'MALE',   '22, Demo Heights', 'Linking Road',
    'Mumbai', 'Maharashtra', '400050', 'RESIDENT_INDIVIDUAL', 'SAMPLE-ENCRYPTED-PAN-0004', '432M', '2026-12-17 11:55+05:30',
    'UNDER_REVIEW', '6402', 'APPLICANT', NULL, NULL); -- no agency reference, so the API does not ask for a result and this one stays under review

INSERT INTO onbrd_sts_hist (appl_id, from_sts_cd, to_sts_cd, chg_by_usr_id, rmrk_txt, cre_ts) VALUES
 (1, NULL,        'DRAFT',     5,    NULL,                                 '2026-06-01 10:00+05:30'),
 (1, 'DRAFT',     'SUBMITTED', 5,    NULL,                                 '2026-06-01 10:20+05:30'),
 (1, 'SUBMITTED', 'APPROVED',  2,    'KRA record validated.',              '2026-06-02 15:30+05:30'),
 (2, NULL,        'DRAFT',     6,    NULL,                                 '2026-06-03 19:00+05:30'),
 (2, 'DRAFT',     'SUBMITTED', 6,    NULL,                                 '2026-06-03 19:30+05:30'),
 (2, 'SUBMITTED', 'APPROVED',  NULL, 'Approved automatically from KRA.',   '2026-06-04 09:00+05:30'),
 (3, NULL,        'DRAFT',     7,    NULL,                                 '2026-07-10 10:30+05:30'),
 (3, 'DRAFT',     'SUBMITTED', 7,    NULL,                                 '2026-07-10 11:00+05:30'),
 (3, 'SUBMITTED', 'APPROVED',  2,    'Address checked against DigiLocker.', '2026-07-11 12:00+05:30'),
 (4, NULL,        'DRAFT',     8,    NULL,                                 '2026-12-17 11:35+05:30'),
 (4, 'DRAFT',     'SUBMITTED', 8,    NULL,                                 '2026-12-17 11:55+05:30');

INSERT INTO kyc_doc (appl_id, doc_typ_cd, strg_key_txt, sha256_hash, mtch_scr, del_aftr_dt) VALUES
 (1, 'SELFIE', 'kyc/2026/06/appl-1/selfie.jpg',  encode(sha256('sample selfie 1'), 'hex'), 96.50000, '2027-06-02'),
 (4, 'SELFIE', 'kyc/2026/12/appl-4/selfie.jpg',  encode(sha256('sample selfie 4'), 'hex'), 91.20000, '2027-12-17');

INSERT INTO prvdr_evnt (prvdr_cd, extl_evnt_id, evnt_typ_cd, pyld_json, sign_vld_ind, proc_ts, err_txt) VALUES
 ('DEMO_KYC',      'evt-kyc-0001', 'kyc.completed',    '{"session": "DEMO-KYC-SESSION-0001", "result": "MATCH"}', TRUE,  '2026-06-02 15:29+05:30', NULL),
 ('DEMO_PAYMENTS', 'evt-pay-0001', 'payment.success',  '{"reference": "DEMO-PAY-UPI-0001", "amount": 50000}',      TRUE,  '2026-09-25 11:02+05:30', NULL),
 ('DEMO_PAYMENTS', 'evt-pay-0002', 'payment.success',  '{"reference": "UNKNOWN"}',                                 FALSE, NULL, 'Signature check failed. Event ignored.');

INSERT INTO bnk_acct (bnk_acct_id, ivstr_id, acct_num_encr_txt, acct_last_4_num, ifsc_cd, bnk_nm, acct_typ_cd, vrfy_sts_cd, nm_mtch_scr, prm_ind) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'SAMPLE-ENCRYPTED-ACCOUNT-0001', '4321', 'DEMO0001234', 'Demo Bank',        'SAVINGS', 'VERIFIED', 98.20000, TRUE),
 (2, 1, 'SAMPLE-ENCRYPTED-ACCOUNT-0002', '8765', 'SMPL0004567', 'Sample Co-op Bank', 'SAVINGS', 'VERIFIED', 95.00000, FALSE),
 (3, 2, 'SAMPLE-ENCRYPTED-ACCOUNT-0003', '1111', 'DEMO0001234', 'Demo Bank',        'SAVINGS', 'VERIFIED', 99.10000, TRUE),
 (4, 3, 'SAMPLE-ENCRYPTED-ACCOUNT-0004', '2468', 'SMPL0000123', 'Sample Co-op Bank', 'SAVINGS', 'VERIFIED', 97.40000, TRUE);

INSERT INTO mndt (mndt_id, ivstr_id, bnk_acct_id, mndt_typ_cd, prvdr_ref_num, umrn_num, max_amt, vld_from_dt, vld_to_dt, sts_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 1, 'ENACH',       'BSE-MNDT-0000001', 'DEMO7000000000000001', 25000.00, '2026-06-20', '2056-06-20', 'ACTIVE'),
 (2, 1, 2, 'UPI_AUTOPAY', 'UPI-MNDT-0000002', NULL,                   15000.00, '2026-06-21', NULL,         'ACTIVE'),
 (3, 3, 4, 'ENACH',       'BSE-MNDT-0000003', NULL,                   10000.00, '2026-12-15', '2056-12-15', 'PENDING');

-- Client codes on the exchange platform. Code 3 is Priya's joint registration with Arjun.
INSERT INTO exch_clnt (exch_clnt_id, ivstr_id, exch_cd, clnt_cd, hldg_mode_cd, sts_cd, rej_rsn_txt) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'BSE_STAR_MF', 'SCPDEMO0001', 'SINGLE',             'ACTIVE',  NULL),
 (2, 2, 'BSE_STAR_MF', 'SCPDEMO0002', 'SINGLE',             'ACTIVE',  NULL),
 (3, 1, 'BSE_STAR_MF', 'SCPDEMO0003', 'ANYONE_OR_SURVIVOR', 'ACTIVE',  NULL),
 (4, 3, 'BSE_STAR_MF', 'SCPDEMO0004', 'SINGLE',             'PENDING', NULL);

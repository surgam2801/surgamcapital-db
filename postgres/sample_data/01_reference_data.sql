-- 01: fund houses, categories, schemes, NAVs, benchmarks, data imports, content, assistant.
-- The fund houses and schemes are fictional ("Demo"). NAVs and returns are made up.

INSERT INTO amc_mstr (amc_mstr_id, amc_cd, amc_nm, rta_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 'DEMO_BHARAT',    'Demo Bharat Mutual Fund',    'CAMS'),
 (2, 'DEMO_SAHYADRI',  'Demo Sahyadri Mutual Fund',  'KFINTECH'),
 (3, 'DEMO_GANGA',     'Demo Ganga Mutual Fund',     'CAMS');

INSERT INTO schm_ctgry_mstr (schm_ctgry_mstr_id, ctgry_cd, ctgry_nm, asst_cls_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 'EQ_LARGE_CAP',  'Large Cap Fund',               'EQUITY'),
 (2, 'EQ_FLEXI_CAP',  'Flexi Cap Fund',               'EQUITY'),
 (3, 'EQ_ELSS',       'ELSS (Tax Saver)',             'EQUITY'),
 (4, 'DEBT_LIQUID',   'Liquid Fund',                  'DEBT'),
 (5, 'HY_AGGRESSIVE', 'Aggressive Hybrid Fund',       'HYBRID');

INSERT INTO mtl_fnd_schm (mtl_fnd_schm_id, amc_id, ctgry_id, amfi_cd, grwth_isin_cd, rinvst_isin_cd, schm_nm,
    sctgry_nm, plan_typ_cd, optn_typ_cd, risk_lvl_cd, expn_ratio_pct, exit_load_txt, aum_amt, min_sip_amt,
    min_lmpsm_amt, fnd_mgr_nm, lnch_dt, ltst_nav_amt, ltst_nav_dt, brws_grp_nm, prch_alwd_ind, sip_alwd_ind,
    exch_schm_cd, ctoff_tm) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 1, '990101', 'INF0DM101G01', NULL, 'Demo Bharat Large Cap Fund - Regular Plan - Growth',
    'Large Cap', 'REGULAR', 'GROWTH', 'VERY_HIGH', 1.65000, '1% if redeemed within 1 year of allotment',
    125000000000.00, 500, 5000, 'A. Demo Manager', '2010-01-04', 85.432100, '2026-12-18', 'Equity', TRUE, TRUE, 'DMBLCRG', '15:00'),
 (2, 1, 3, '990102', 'INF0DM102G01', NULL, 'Demo Bharat ELSS Tax Saver Fund - Regular Plan - Growth',
    'ELSS', 'REGULAR', 'GROWTH', 'VERY_HIGH', 1.80000, 'Nil. Units are locked in for 3 years',
    42000000000.00, 500, 500, 'B. Demo Manager', '2012-03-15', 112.875000, '2026-12-18', 'Tax saving', TRUE, TRUE, 'DMBELRG', '15:00'),
 (3, 2, 2, '990201', 'INF0DM201G01', NULL, 'Demo Sahyadri Flexi Cap Fund - Regular Plan - Growth',
    'Flexi Cap', 'REGULAR', 'GROWTH', 'VERY_HIGH', 1.72000, '1% if redeemed within 1 year of allotment',
    68000000000.00, 1000, 5000, 'C. Demo Manager', '2015-07-01', 46.218700, '2026-12-18', 'Equity', TRUE, TRUE, 'DMSFCRG', '15:00'),
 (4, 2, 4, '990202', 'INF0DM202G01', NULL, 'Demo Sahyadri Liquid Fund - Regular Plan - Growth',
    'Liquid', 'REGULAR', 'GROWTH', 'LOW_TO_MODERATE', 0.32000, 'Graded exit load if redeemed within 7 days',
    150000000000.00, 1000, 1000, 'D. Demo Manager', '2008-11-20', 3125.678900, '2026-12-18', 'Debt', TRUE, TRUE, 'DMSLQRG', '13:30'),
 (5, 3, 5, '990301', 'INF0DM301I01', 'INF0DM301R01', 'Demo Ganga Aggressive Hybrid Fund - Regular Plan - IDCW',
    'Aggressive Hybrid', 'REGULAR', 'IDCW', 'HIGH', 1.90000, '1% if redeemed within 1 year of allotment',
    23000000000.00, 500, 5000, 'E. Demo Manager', '2014-02-10', 24.310500, '2026-12-18', 'Hybrid', TRUE, TRUE, 'DMGAHRI', '15:00'),
 (6, 3, 1, '990302', 'INF0DM302G01', NULL, 'Demo Ganga Bluechip Fund - Direct Plan - Growth',
    'Large Cap', 'DIRECT', 'GROWTH', 'VERY_HIGH', 0.85000, '1% if redeemed within 1 year of allotment',
    31000000000.00, 500, 5000, 'F. Demo Manager', '2013-01-01', 61.904400, '2026-12-18', 'Equity', TRUE, FALSE, 'DMGBCDG', '15:00');

INSERT INTO schm_bmrk (schm_bmrk_id, schm_id, bmrk_nm, bmrk_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'NIFTY 100 TRI',                      'NIFTY100_TRI'),
 (2, 2, 'NIFTY 500 TRI',                      'NIFTY500_TRI'),
 (3, 3, 'NIFTY 500 TRI',                      'NIFTY500_TRI'),
 (4, 4, 'CRISIL Liquid Debt A-I Index',       'CRISIL_LIQUID_AI'),
 (5, 5, 'CRISIL Hybrid 35+65 Aggressive Index','CRISIL_HYBRID_AGG'),
 (6, 6, 'NIFTY 100 TRI',                      'NIFTY100_TRI');

-- Daily NAV for every business day from 1 June to 18 December 2026. Ends at each scheme's latest NAV.
INSERT INTO schm_nav_hist (schm_id, nav_dt, nav_amt)
SELECT s.mtl_fnd_schm_id, d::date,
       round(s.ltst_nav_amt * (1 + s.drift * (d::date - DATE '2026-12-18') + s.wobble * sin((d::date - DATE '2026-12-18') / 9.0)::numeric), 6)
FROM (SELECT mtl_fnd_schm_id, ltst_nav_amt,
             CASE ctgry_id WHEN 4 THEN 0.00018 WHEN 5 THEN 0.00035 ELSE 0.00045 END AS drift,
             CASE ctgry_id WHEN 4 THEN 0.0001  WHEN 5 THEN 0.008   ELSE 0.015   END AS wobble
      FROM mtl_fnd_schm) s
CROSS JOIN generate_series(DATE '2026-06-01', DATE '2026-12-18', INTERVAL '1 day') d
WHERE extract(isodow FROM d) < 6;

INSERT INTO bmrk_idx_val (bmrk_cd, val_dt, close_val)
SELECT b.cd, d::date,
       round(b.lvl * (1 + b.drift * (d::date - DATE '2026-12-18') + b.wobble * sin((d::date - DATE '2026-12-18') / 9.0)::numeric), 6)
FROM (VALUES ('NIFTY100_TRI', 34250.50, 0.00042, 0.014), ('NIFTY500_TRI', 33120.75, 0.00045, 0.016),
             ('CRISIL_LIQUID_AI', 4520.10, 0.00018, 0.0001), ('CRISIL_HYBRID_AGG', 21870.30, 0.00033, 0.008)) b(cd, lvl, drift, wobble)
CROSS JOIN generate_series(DATE '2026-06-01', DATE '2026-12-18', INTERVAL '1 day') d
WHERE extract(isodow FROM d) < 6;

INSERT INTO schm_perf_snpsht (schm_id, as_of_dt, rtn_1_mo_pct, rtn_3_mo_pct, rtn_6_mo_pct, rtn_1_yr_pct,
    rtn_3_yr_pct, rtn_5_yr_pct, rtn_10_yr_pct, rtn_since_incpt_pct) VALUES
 (1, '2026-12-18', 1.21, 3.85, 7.40, 13.20, 14.10, 13.60, 12.40, 13.90),
 (2, '2026-12-18', 1.45, 4.10, 8.25, 15.80, 16.20, 15.10, 14.30, 15.70),
 (3, '2026-12-18', 1.60, 4.55, 9.10, 16.40, 17.05, 16.20, NULL,  15.20),
 (4, '2026-12-18', 0.55, 1.68, 3.35,  6.85,  6.60,  5.70,  6.40,  6.90),
 (5, '2026-12-18', 0.95, 2.80, 5.60, 11.30, 12.10, 11.80, NULL,  11.60),
 (6, '2026-12-18', 1.28, 4.02, 7.85, 14.10, 15.00, 14.40, NULL,  13.80);

INSERT INTO schm_doc (schm_id, doc_typ_cd, ttl_txt, url_txt, publ_dt) VALUES
 (1, 'FACTSHEET', 'Factsheet - November 2026',            'https://example.com/demo-bharat/large-cap/factsheet-2026-11.pdf', '2026-12-10'),
 (1, 'SID',       'Scheme Information Document',          'https://example.com/demo-bharat/large-cap/sid.pdf',               '2026-04-01'),
 (2, 'KIM',       'Key Information Memorandum',           'https://example.com/demo-bharat/elss/kim.pdf',                    '2026-04-01'),
 (4, 'FACTSHEET', 'Factsheet - November 2026',            'https://example.com/demo-sahyadri/liquid/factsheet-2026-11.pdf',  '2026-12-10');

-- Data imports ---------------------------------------------------------------
INSERT INTO data_prvdr_mstr (data_prvdr_mstr_id, prvdr_cd, prvdr_nm) OVERRIDING SYSTEM VALUE VALUES
 (1, 'AMFI',        'Association of Mutual Funds in India (daily NAV file)'),
 (2, 'BSE_STAR_MF', 'BSE StAR MF (scheme master)');

INSERT INTO data_sync_job (data_sync_job_id, prvdr_id, job_cd, sched_exprsn_txt, enbl_ind) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'AMFI_DAILY_NAV',    '0 30 23 * * MON-FRI', TRUE),
 (2, 2, 'BSE_SCHEME_MASTER', '0 0 6 * * SUN',       FALSE);

INSERT INTO data_sync_exec (data_sync_exec_id, job_id, sts_cd, strt_ts, fnsh_ts, read_rec_cnt, wrtn_rec_cnt, rej_rec_cnt, err_msg_txt) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'PARTIAL', '2026-12-18 23:30:00+05:30', '2026-12-18 23:31:12+05:30', 3, 2, 1, NULL),
 (2, 1, 'SUCCESS', '2026-12-17 23:30:00+05:30', '2026-12-17 23:31:05+05:30', 2, 2, 0, NULL);

INSERT INTO data_qlty_issu (exec_id, svrty_cd, issu_cd, rec_key_txt, dtl_txt, rslv_ts) VALUES
 (1, 'WARNING', 'UNKNOWN_SCHEME', '999999', 'AMFI code 999999 is not in the scheme master. Line skipped.', NULL);

INSERT INTO amfi_sync_exec (amfi_sync_exec_id, exec_id, src_url_txt, src_chksum_txt, nav_dt) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'https://www.amfiindia.com/spages/NAVAll.txt', encode(sha256('sample NAV file 2026-12-18'), 'hex'), '2026-12-18');

INSERT INTO amfi_src_rec_aud (amfi_exec_id, line_num, raw_rec_txt, otcm_cd, err_msg_txt) VALUES
 (1, 1, '990101;INF0DM101G01;-;Demo Bharat Large Cap Fund - Regular Plan - Growth;85.4321;18-Dec-2026', 'ACCEPTED', NULL),
 (1, 2, '990202;INF0DM202G01;-;Demo Sahyadri Liquid Fund - Regular Plan - Growth;3125.6789;18-Dec-2026', 'ACCEPTED', NULL),
 (1, 3, '999999;-;-;Unknown Demo Fund - Growth;10.0000;18-Dec-2026', 'REJECTED', 'Scheme code not in the scheme master');

-- Content and assistant -------------------------------------------------------
INSERT INTO cntnt_item (item_typ_cd, slug_txt, lang_cd, ttl_txt, smry_txt, icon_cd, body_json, cntnt_ver_num, publ_ts) VALUES
 ('ARTICLE', 'what-is-a-sip', 'en', 'What is a SIP?', 'Invest a fixed amount every month, automatically.', 'calendar',
  '[{"heading": "How a SIP works", "body": "A Systematic Investment Plan invests a fixed amount in a fund on the same day each month."},
    {"heading": "Why investors use it", "body": "It builds a habit and spreads purchases across market ups and downs."}]', 1, '2026-06-01 09:00+05:30'),
 ('ARTICLE', 'what-is-a-sip', 'hi', 'SIP क्या है?', 'हर महीने एक तय राशि अपने आप निवेश करें।', 'calendar',
  '[{"heading": "SIP कैसे काम करता है", "body": "हर महीने एक तय तारीख को फंड में तय राशि निवेश होती है।"}]', 1, '2026-06-01 09:00+05:30'),
 ('PAGE', 'terms-of-use', 'en', 'Terms of use', NULL, NULL,
  '[{"heading": "Terms", "body": "Sample terms, version 1. Not legal text."}]', 1, '2026-05-01 09:00+05:30'),
 ('PAGE', 'terms-of-use', 'en', 'Terms of use', NULL, NULL,
  '[{"heading": "Terms", "body": "Sample terms, version 2. Not legal text."}]', 2, '2026-11-01 09:00+05:30');

INSERT INTO asstnt_topic (topic_cd, lang_cd, kywd_txt, ans_txt, actn_json, ofr_team_ind) VALUES
 ('SIP_BASICS', 'en', ARRAY['sip', 'systematic investment', 'monthly investment'],
  'A SIP invests a fixed amount in a fund every month. You can pause or stop it at any time.',
  '[{"label": "Start a SIP", "route": "/invest/sip"}]', FALSE),
 ('SIP_BASICS', 'hi', ARRAY['sip', 'मासिक निवेश'],
  'SIP में हर महीने एक तय राशि फंड में निवेश होती है। आप इसे कभी भी रोक सकते हैं।',
  '[{"label": "SIP शुरू करें", "route": "/invest/sip"}]', FALSE),
 ('KYC_STATUS', 'en', ARRAY['kyc', 'verification', 'pending'],
  'KYC usually completes within 2 working days. You can check its status under Profile.',
  '[{"label": "Check KYC status", "route": "/profile/kyc"}]', TRUE);

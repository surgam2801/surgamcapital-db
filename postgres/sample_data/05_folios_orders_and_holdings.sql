-- 05: folios, joint holders, nominees, orders, SIPs, payments, transactions, holdings and reports.
-- Units and NAVs are taken from the NAV history in 01, so holdings agree with transactions.

INSERT INTO folio (folio_id, folio_num, amc_id, ivstr_id, hldg_mode_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, '9900101/21', 1, 1, 'SINGLE'),
 (2, '9902000451', 2, 1, 'SINGLE'),
 (3, 'DG30000077', 3, 1, 'ANYONE_OR_SURVIVOR'),
 (4, '9900102/35', 1, 2, 'SINGLE'),
 (5, '9902000990', 2, 3, 'SINGLE');

INSERT INTO folio_hldr (folio_id, hldr_seq_num, ivstr_id, full_nm, brth_dt, pan_encr_txt, pan_last_4_num) VALUES
 (3, 2, 2, 'Arjun Sharma', '1988-11-02', 'SAMPLE-ENCRYPTED-PAN-0002', '567K');

-- Nominees: shares on folio 1, equal shares (none given) on the default and on folio 3,
-- an opt-out on folio 4, and one nominee with optional contact details on folio 5.
INSERT INTO nmne (ivstr_id, folio_id, nmne_seq_num, full_nm, rltn_cd, minor_ind, brth_dt, shr_pct, grdn_nm,
    mob_num, email_addr, id_doc_typ_cd, id_doc_num_encr_txt, opt_out_ind) VALUES
 (1, 1,    1, 'Arjun Sharma', 'SPOUSE',   FALSE, NULL,         60.00000, NULL,           NULL, NULL, NULL, NULL, FALSE),
 (1, 1,    2, 'Aanya Sharma', 'DAUGHTER', TRUE,  '2016-02-10', 40.00000, 'Arjun Sharma', '+919000000006', NULL, NULL, NULL, FALSE),
 (1, NULL, 1, 'Arjun Sharma', 'SPOUSE',   FALSE, NULL,         NULL,     NULL,           NULL, NULL, NULL, NULL, FALSE),
 (1, 3,    1, 'Meera Iyer',   'MOTHER',   FALSE, NULL,         NULL,     NULL,           NULL, NULL, NULL, NULL, FALSE),
 (1, 3,    2, 'Aanya Sharma', 'DAUGHTER', TRUE,  '2016-02-10', NULL,     'Arjun Sharma', NULL, NULL, NULL, NULL, FALSE),
 (2, 4,    NULL, NULL,        NULL,       FALSE, NULL,         NULL,     NULL,           NULL, NULL, NULL, NULL, TRUE),
 (3, 5,    1, 'Priya Sharma', 'DAUGHTER', FALSE, NULL,         100.00000, NULL,          '+919000000005', 'priya.sharma@example.com',
    'PAN', 'SAMPLE-ENCRYPTED-PAN-0001', FALSE);

-- Orders -------------------------------------------------------------------------
--   1  SIP set-up in two schemes (Priya, goal 1)          SUCCESSFUL
--   2  Lump sum in the liquid fund (Priya)                SUCCESSFUL
--   3  Redemption of 5 liquid fund units (Priya)          SUCCESSFUL
--   4  Lump sum in ELSS, no EUIN (Arjun)                  PROCESSING
--   5  Lump sum in the hybrid fund, joint folio (Priya)   SUCCESSFUL
--   6  Lump sum rejected by the exchange (Meera)          FAILED
INSERT INTO ord (ord_id, ref_num, ivstr_id, prtnr_id, exch_clnt_id, euin_num, euin_decl_ind, ord_typ_cd, goal_id,
    tot_amt, sts_cd, otp_vrfy_ts, idmpt_key_txt, cre_ts) OVERRIDING SYSTEM VALUE VALUES
 (1, 'ORD-2026-000001', 1, 1,    1,    'E990011', TRUE,  'SIP',        1,    10000.00,  'SUCCESSFUL', '2026-07-01 10:05+05:30', 'idem-demo-0001', '2026-07-01 10:04+05:30'),
 (2, 'ORD-2026-000002', 1, 1,    1,    'E990011', TRUE,  'LUMPSUM',    NULL, 50000.00,  'SUCCESSFUL', '2026-09-25 11:00+05:30', 'idem-demo-0002', '2026-09-25 10:59+05:30'),
 (3, 'ORD-2026-000003', 1, 1,    1,    'E990011', TRUE,  'REDEMPTION', NULL, NULL,      'SUCCESSFUL', '2026-12-10 12:30+05:30', 'idem-demo-0003', '2026-12-10 12:29+05:30'),
 (4, 'ORD-2026-000004', 2, 1,    2,    NULL,      FALSE, 'LUMPSUM',    NULL, 25000.00,  'PROCESSING', '2026-12-18 14:10+05:30', 'idem-demo-0004', '2026-12-18 14:09+05:30'),
 (5, 'ORD-2026-000005', 1, 1,    3,    'E990011', TRUE,  'LUMPSUM',    2,    100000.00, 'SUCCESSFUL', '2026-08-10 11:30+05:30', 'idem-demo-0005', '2026-08-10 11:29+05:30'),
 (6, 'ORD-2026-000006', 3, 2,    4,    'E990021', TRUE,  'LUMPSUM',    3,    20000.00,  'FAILED',     '2026-12-16 10:15+05:30', 'idem-demo-0006', '2026-12-16 10:14+05:30');

-- First allotment NAV on or after a date, used below.
CREATE FUNCTION pg_temp.nav_on(p_schm bigint, p_dt date) RETURNS TABLE (nav_dt date, nav_amt numeric) LANGUAGE sql AS $$
    SELECT nav_dt, nav_amt FROM schm_nav_hist WHERE schm_id = p_schm AND nav_dt >= p_dt ORDER BY nav_dt LIMIT 1
$$;

INSERT INTO ord_line (ord_line_id, ord_id, schm_id, folio_id, ord_line_amt, unt_qty, rdm_all_ind, exch_ord_id, sts_cd,
    rej_rsn_txt, allot_unt_qty, allot_nav_amt, allot_dt) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 1, 1,    6000.00,  NULL,   FALSE, 'BSE-5000000101', 'ALLOTTED',  NULL, NULL, NULL, NULL),
 (2, 1, 3, 2,    4000.00,  NULL,   FALSE, 'BSE-5000000102', 'ALLOTTED',  NULL, NULL, NULL, NULL),
 (3, 2, 4, 2,    50000.00, NULL,   FALSE, 'BSE-5000000201', 'ALLOTTED',  NULL, NULL, NULL, NULL),
 (4, 3, 4, 2,    NULL,     5.0000, FALSE, 'BSE-5000000301', 'ALLOTTED',  NULL, NULL, NULL, NULL),
 (5, 4, 2, 4,    25000.00, NULL,   FALSE, 'BSE-5000000401', 'SUBMITTED', NULL, NULL, NULL, NULL),
 (6, 5, 5, 3,    100000.00, NULL,  FALSE, 'BSE-5000000501', 'ALLOTTED',  NULL, NULL, NULL, NULL),
 (7, 6, 4, NULL, 20000.00, NULL,   FALSE, NULL,             'REJECTED',  'Client code is not active on the exchange', NULL, NULL, NULL);

-- SIPs, instalments and their payments ------------------------------------------
INSERT INTO sip_plan (sip_plan_id, ord_line_id, ivstr_id, schm_id, folio_id, goal_id, mndt_id, sip_amt, sip_dy_num,
    step_up_pct, step_up_freq_cd, strt_dt, end_dt, nxt_instl_dt, paus_untl_dt, sts_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 1, 1, 1, 1, 1, 6000.00, 5, 10.00000, 'YEARLY', '2026-07-05', NULL, '2027-01-05', NULL, 'ACTIVE'),
 (2, 2, 1, 3, 2, 1, 1, 4000.00, 5, NULL,     NULL,     '2026-07-05', NULL, '2027-01-05', NULL, 'ACTIVE');

-- Six monthly instalments from July to December, and January's still due.
-- The October instalment of SIP 2 failed for lack of funds.
INSERT INTO sip_instl (sip_instl_id, sip_plan_id, instl_num, due_dt, instl_amt, sts_cd, fail_rsn_txt) OVERRIDING SYSTEM VALUE
SELECT (p.sip_plan_id - 1) * 7 + n, p.sip_plan_id, n, (p.strt_dt + make_interval(months => n - 1))::date, p.sip_amt,
       CASE WHEN n = 7 THEN 'DUE' WHEN p.sip_plan_id = 2 AND n = 4 THEN 'FAILED' ELSE 'ALLOTTED' END,
       CASE WHEN p.sip_plan_id = 2 AND n = 4 THEN 'Debit failed: insufficient balance' END
FROM sip_plan p CROSS JOIN generate_series(1, 7) n;

INSERT INTO pymt (sip_instl_id, bnk_acct_id, mndt_id, prvdr_ref_num, pymt_mthd_cd, pymt_amt, sts_cd, paid_ts)
SELECT i.sip_instl_id, 1, 1, 'DEMO-NACH-' || lpad(i.sip_instl_id::text, 6, '0'), 'ENACH', i.instl_amt,
       CASE i.sts_cd WHEN 'FAILED' THEN 'FAILED' ELSE 'SUCCESSFUL' END,
       CASE WHEN i.sts_cd <> 'FAILED' THEN i.due_dt + TIME '10:00' AT TIME ZONE 'Asia/Kolkata' END
FROM sip_instl i WHERE i.sts_cd <> 'DUE';

INSERT INTO pymt (ord_id, bnk_acct_id, mndt_id, prvdr_ref_num, pymt_mthd_cd, pymt_amt, sts_cd, paid_ts) VALUES
 (2, 1, NULL, 'DEMO-PAY-UPI-0001',    'UPI',         50000.00,  'SUCCESSFUL', '2026-09-25 11:01+05:30'),
 (4, 3, NULL, 'DEMO-PAY-NB-0004',     'NET_BANKING', 25000.00,  'PROCESSING', NULL),
 (5, 1, NULL, 'DEMO-PAY-UPI-0005',    'UPI',         100000.00, 'SUCCESSFUL', '2026-08-10 11:31+05:30');

-- Transactions confirmed by the registrars ----------------------------------------
INSERT INTO txn (folio_id, schm_id, ord_line_id, txn_typ_cd, trd_dt, txn_amt, unt_qty, nav_amt, src_cd, src_ref_num)
SELECT p.folio_id, p.schm_id, p.ord_line_id, 'SIP', n.nav_dt, i.instl_amt, round(i.instl_amt / n.nav_amt, 3), n.nav_amt,
       a.rta_cd, a.rta_cd || '-SIP-' || lpad(i.sip_instl_id::text, 8, '0')
FROM sip_instl i JOIN sip_plan p USING (sip_plan_id) JOIN mtl_fnd_schm s ON s.mtl_fnd_schm_id = p.schm_id
JOIN amc_mstr a ON a.amc_mstr_id = s.amc_id CROSS JOIN LATERAL pg_temp.nav_on(p.schm_id, i.due_dt) n
WHERE i.sts_cd = 'ALLOTTED';

INSERT INTO txn (folio_id, schm_id, ord_line_id, txn_typ_cd, trd_dt, txn_amt, unt_qty, nav_amt, src_cd, src_ref_num)
SELECT l.folio_id, l.schm_id, l.ord_line_id, x.typ, n.nav_dt,
       coalesce(l.ord_line_amt, round(l.unt_qty * n.nav_amt, 2)),
       coalesce(l.unt_qty, round(l.ord_line_amt / n.nav_amt, 3)), n.nav_amt,
       a.rta_cd, a.rta_cd || '-' || x.typ || '-' || lpad(l.ord_line_id::text, 8, '0')
FROM ord_line l JOIN (VALUES (3, 'PURCHASE', DATE '2026-09-25'), (4, 'REDEMPTION', DATE '2026-12-10'), (6, 'PURCHASE', DATE '2026-08-10')) x(line, typ, dt)
  ON x.line = l.ord_line_id
JOIN mtl_fnd_schm s ON s.mtl_fnd_schm_id = l.schm_id JOIN amc_mstr a ON a.amc_mstr_id = s.amc_id
CROSS JOIN LATERAL pg_temp.nav_on(l.schm_id, x.dt) n;

-- Copy each allotment back to its order line (SIP lines show the first instalment).
-- These are updates, so the history triggers save the earlier versions.
UPDATE ord_line l SET allot_unt_qty = t.unt_qty, allot_nav_amt = t.nav_amt, allot_dt = t.trd_dt
FROM (SELECT DISTINCT ON (ord_line_id) ord_line_id, unt_qty, nav_amt, trd_dt FROM txn ORDER BY ord_line_id, trd_dt) t
WHERE t.ord_line_id = l.ord_line_id;

-- Holdings, worked out from the transactions. Redeemed units take the cost of the oldest units.
INSERT INTO hldg (folio_id, schm_id, unt_qty, cost_amt, avg_nav_amt, xirr_pct, last_txn_dt)
SELECT folio_id, schm_id, units, cost, round(cost / units, 6), NULL, last_dt
FROM (
    SELECT folio_id, schm_id,
           sum(CASE WHEN txn_typ_cd = 'REDEMPTION' THEN -unt_qty ELSE unt_qty END) AS units,
           round(sum(CASE WHEN txn_typ_cd = 'REDEMPTION' THEN 0 ELSE txn_amt END)
                 - sum(CASE WHEN txn_typ_cd = 'REDEMPTION' THEN unt_qty ELSE 0 END)
                   * (sum(CASE WHEN txn_typ_cd = 'REDEMPTION' THEN 0 ELSE txn_amt END)
                      / sum(CASE WHEN txn_typ_cd = 'REDEMPTION' THEN 0 ELSE unt_qty END)), 2) AS cost,
           max(trd_dt) AS last_dt
    FROM txn GROUP BY folio_id, schm_id
) h;

-- Daily value of each holding for December, for the portfolio chart.
INSERT INTO ptfl_snpsht (ivstr_id, hldg_id, snpsht_dt, invst_amt, mkt_val_amt)
SELECT f.ivstr_id, h.hldg_id, n.nav_dt, round(v.cost, 2), round(v.units * n.nav_amt, 2)
FROM hldg h JOIN folio f USING (folio_id)
JOIN schm_nav_hist n ON n.schm_id = h.schm_id AND n.nav_dt BETWEEN DATE '2026-12-01' AND DATE '2026-12-18'
CROSS JOIN LATERAL (
    SELECT sum(CASE WHEN t.txn_typ_cd = 'REDEMPTION' THEN -t.unt_qty ELSE t.unt_qty END) AS units,
           sum(CASE WHEN t.txn_typ_cd = 'REDEMPTION' THEN 0 ELSE t.txn_amt END)
             - sum(CASE WHEN t.txn_typ_cd = 'REDEMPTION' THEN t.unt_qty ELSE 0 END) * h.avg_nav_amt AS cost
    FROM txn t WHERE t.folio_id = h.folio_id AND t.schm_id = h.schm_id AND t.trd_dt <= n.nav_dt
) v
WHERE v.units > 0;

INSERT INTO rpt_file (ivstr_id, rpt_typ_cd, fin_yr_cd, strg_key_txt, sts_cd, expr_ts) VALUES
 (1, 'STATEMENT',     '2026-27', 'reports/ivstr-1/statement-2026-12-01.pdf', 'READY',   '2027-01-01 23:59+05:30'),
 (1, 'CAPITAL_GAINS', '2026-27', NULL,                                       'PENDING', NULL),
 (3, 'STATEMENT',     '2026-27', NULL,                                       'FAILED',  NULL);

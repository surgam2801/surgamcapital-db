-- 04: goals, target asset mix, watchlists, support chats and callback requests.

-- Target amounts: today's cost grown by 6% a year. Monthly SIP: what reaches it at 12% a year.
INSERT INTO goal (goal_id, ivstr_id, goal_typ_cd, goal_nm, curr_amt, tgt_amt, tgt_yr, infl_pct, rtn_pct, reqd_mo_sip_amt, sts_cd) OVERRIDING SYSTEM VALUE VALUES
 (1, 1, 'EDUCATION',  'Aanya''s college',     2000000.00,  4024393.00, 2038, 6.00000, 12.00000, 12490.00, 'ACTIVE'),
 (2, 1, 'RETIREMENT', 'Retirement at 60',   10000000.00, 40489346.00, 2050, 6.00000, 12.00000, 24210.00, 'ACTIVE'),
 (3, 3, 'TRAVEL',     'Char Dham yatra',      300000.00,   318000.00, 2027, 6.00000,  7.00000, 24800.00, 'ACTIVE');

INSERT INTO goal_plan_line (goal_id, schm_id, shr_pct, set_by_usr_id, vld_from_dt, vld_to_dt) VALUES
 (1, 1, 50.00000, 3,    '2026-06-15', '2026-06-30'),
 (1, 1, 60.00000, 3,    '2026-07-01', NULL),
 (1, 3, 40.00000, 3,    '2026-07-01', NULL),
 (2, 2, 50.00000, NULL, '2026-07-01', NULL),
 (2, 5, 50.00000, NULL, '2026-07-01', NULL),
 (3, 4, 100.00000, 4,   '2026-12-01', NULL);

INSERT INTO tgt_alloc (ivstr_id, asst_cls_cd, tgt_pct, set_by_usr_id) VALUES
 (1, 'EQUITY', 70.00000, 3),
 (1, 'DEBT',   20.00000, 3),
 (1, 'HYBRID', 10.00000, 3),
 (3, 'DEBT',   60.00000, 4),
 (3, 'EQUITY', 40.00000, 4);

INSERT INTO ivstr_schm_wtchlst (usr_id, schm_id) VALUES
 (5, 2), (5, 6), (8, 1), (8, 4);

INSERT INTO supp_cnvrs (supp_cnvrs_id, usr_id, prtnr_id, sts_cd, last_msg_ts) OVERRIDING SYSTEM VALUE VALUES
 (1, 5, 1,    'OPEN',   '2026-12-18 18:20+05:30'),
 (2, 7, 2,    'CLOSED', '2026-11-05 12:10+05:30');

INSERT INTO supp_msg (cnvrs_id, sndr_typ_cd, body_txt, cre_ts) VALUES
 (1,    'INVESTOR',  'Can I increase my large cap SIP from January?',                                   '2026-12-18 18:05+05:30'),
 (1,    'ASSISTANT', 'Yes. Your SIP already steps up by 10% every year. Asha can also change it for you.', '2026-12-18 18:05+05:30'),
 (1,    'ADVISOR',   'Hi Priya, I will call you on Monday to review both goals.',                       '2026-12-18 18:20+05:30'),
 (2,    'INVESTOR',  'Has my mandate been approved?',                                                   '2026-11-05 12:00+05:30'),
 (2,    'ADVISOR',   'Not yet. The bank usually takes 3 to 5 working days.',                             '2026-11-05 12:10+05:30'),
 (NULL, 'INVESTOR',  'What is the minimum SIP amount?',                                                 '2026-12-15 21:30+05:30'),
 (NULL, 'ASSISTANT', 'Most schemes accept SIPs from 500 rupees a month.',                                '2026-12-15 21:30+05:30');

INSERT INTO clbk_rqst (ref_num, usr_id, mob_num, topic_txt, slot_strt_ts, slot_end_ts, sts_cd, asgn_to_usr_id) VALUES
 ('CB-2026-000001', 5,    NULL,            'Review my goals',             '2026-12-21 11:00+05:30', '2026-12-21 11:30+05:30', 'ASSIGNED',  3),
 ('CB-2026-000002', NULL, '+919000000099', 'How to start investing',      '2026-12-22 17:00+05:30', '2026-12-22 17:30+05:30', 'REQUESTED', NULL),
 ('CB-2026-000003', 7,    NULL,            'Mandate approval',            '2026-11-06 10:00+05:30', '2026-11-06 10:30+05:30', 'COMPLETED', 4);

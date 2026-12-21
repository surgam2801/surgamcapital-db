# Data dictionary

All 95 tables and 1373 columns in `surgam_dev`. Names follow the [naming standard](naming/NAMING_STANDARD.md).

Tables marked "assumed columns" already exist in the backend, but their real columns have not been checked.

Columns listed after the audit columns were added in V13, because PostgreSQL adds new columns at the end.

## Tables

| Table | Business name | Definition | Origin |
|---|---|---|---|
| [`amc_mstr`](#amc_mstr) | AMC Master | Asset management companies (AMCs), also called fund houses, whose schemes are offered. | Existing (assumed columns) |
| [`amfi_src_rec_aud`](#amfi_src_rec_aud) | AMFI Source Record Audit | Every line read from an AMFI NAV file and what was done with it, so that any NAV can be traced to its source. | Existing (assumed columns) |
| [`amfi_sync_exec`](#amfi_sync_exec) | AMFI Sync Execution | Details of each import of AMFI's daily NAV file. | Existing (assumed columns) |
| [`asstnt_topic`](#asstnt_topic) | Assistant Topic | Approved questions and answers used by the Sakhi assistant in the app. | New in V6 |
| [`aud_evnt`](#aud_evnt) | Audit Event | Permanent record of security and business actions, kept as evidence for audits and regulators. Rows are never deleted. | Existing (assumed columns) |
| [`bmrk_idx_val`](#bmrk_idx_val) | Benchmark Index Value | Daily closing value of each benchmark index, used to compare a scheme with its benchmark. | New in V5 |
| [`bnk_acct`](#bnk_acct) | Bank Account | Bank accounts registered by an investor. SIP and purchase money comes from them and redemption money is paid into them. | New in V7 |
| [`bnk_acct_hist`](#bnk_acct_hist) | Bank Account History | Earlier versions of bnk_acct rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`bse_rqst`](#bse_rqst) | BSE Request | Every call made to the BSE StAR MF exchange platform, with what was sent and received, kept as evidence if an order is disputed. | New in V12 |
| [`clbk_rqst`](#clbk_rqst) | Callback Request | Requests from investors or visitors for a phone call at a chosen time. | New in V6 |
| [`cmplnc_alrt`](#cmplnc_alrt) | Compliance Alert | Situations that the compliance team must look at, such as an order riskier than the investor's profile. | New in V12 |
| [`cnsnt_rec`](#cnsnt_rec) | Consent Record | Proof of each consent a user gave, refused or withdrew, with the wording version and time. Rows are only added, never changed. | New in V7 |
| [`cntnt_item`](#cntnt_item) | Content Item | Articles and fixed pages shown in the app, such as investor education, terms of use and the privacy policy, by language and version. | New in V5 |
| [`data_prvdr_mstr`](#data_prvdr_mstr) | Data Provider Master | Outside sources that scheme and NAV data is imported from, such as AMFI. | Existing (assumed columns) |
| [`data_qlty_issu`](#data_qlty_issu) | Data Quality Issue | Problems found in imported data, such as a missing NAV or an unknown scheme, kept until they are resolved. | Existing (assumed columns) |
| [`data_sync_exec`](#data_sync_exec) | Data Sync Execution | One row for each run of an import job, with its result and record counts. | Existing (assumed columns) |
| [`data_sync_job`](#data_sync_job) | Data Sync Job | Scheduled jobs that import data from each provider, such as the daily NAV import. | Existing (assumed columns) |
| [`exch_clnt`](#exch_clnt) | Exchange Client | Investor's registration with an exchange platform, such as BSE StAR MF. Its client code is needed for every order sent there. | New in V8 |
| [`exch_clnt_hist`](#exch_clnt_hist) | Exchange Client History | Earlier versions of exch_clnt rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`fmly_grp`](#fmly_grp) | Family Group | Families whose members' portfolios can be viewed together. Each investor still owns their own folios. | New in V6 |
| [`fmly_grp_mbr`](#fmly_grp_mbr) | Family Group Member | Members of each family group and whether each one has agreed to share their portfolio. | New in V6 |
| [`fmly_grp_mbr_hist`](#fmly_grp_mbr_hist) | Family Group Member History | Earlier versions of fmly_grp_mbr rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`fnd_fact`](#fnd_fact) | Fund Fact | Figures about a fund that no free source publishes, such as how long its manager has been in charge. Loaded from a sheet for now. | New in V12 |
| [`fnd_scr`](#fnd_scr) | Fund Score | Score of every fund in a review, including those that failed, so a decision can be explained later. | New in V12 |
| [`fnd_scr_ctgry`](#fnd_scr_ctgry) | Fund Score Category | SEBI fund categories that are scored, and the benchmark for each. A category that is not listed is not scored. | New in V12 |
| [`fnd_scr_fctr`](#fnd_scr_fctr) | Fund Score Factor | What makes up a fund's score and how much each part counts. | New in V12 |
| [`fnd_scr_fltr`](#fnd_scr_fltr) | Fund Score Filter | Minimums a fund must meet to be recommended. A fund without the figure fails too. | New in V12 |
| [`fnd_scr_idx`](#fnd_scr_idx) | Fund Score Index | Index fund whose returns stand in for an index while bmrk_idx_val has no values for that index. | New in V12 |
| [`fnd_scr_ver`](#fnd_scr_ver) | Fund Score Version | Versions of the rules used to score funds for the recommended list. A version that has been used is never changed; a change is a new version. | New in V12 |
| [`folio`](#folio) | Folio | Account an investor holds with a fund house. One folio can hold several of that fund house's schemes. | New in V9 |
| [`folio_hist`](#folio_hist) | Folio History | Earlier versions of folio rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`folio_hldr`](#folio_hldr) | Folio Holder | Second and third holders of a joint folio. The first holder is kept on the folio itself. | New in V9 |
| [`folio_hldr_hist`](#folio_hldr_hist) | Folio Holder History | Earlier versions of folio_hldr rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`goal`](#goal) | Goal | Financial goals an investor is saving for, such as education or retirement, with the amount and year. | New in V6 |
| [`goal_plan_line`](#goal_plan_line) | Goal Plan Line | Schemes chosen for a goal and the share of the goal's investment that goes to each. | New in V6 |
| [`hldg`](#hldg) | Holding | Units an investor holds now in each scheme of a folio, worked out from confirmed transactions. | New in V9 |
| [`ivstr_exch_prfl`](#ivstr_exch_prfl) | Investor Exchange Profile | What an exchange platform needs to know about an investor beyond KYC: occupation, income, address and FATCA answers. One row for each investor. | New in V12 |
| [`ivstr_prfl`](#ivstr_prfl) | Investor Profile | Investor who owns the investments: identity confirmed by KYC, tax status, assigned distributor and app preferences. | New in V6 |
| [`ivstr_prfl_hist`](#ivstr_prfl_hist) | Investor Profile History | Earlier versions of ivstr_prfl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`ivstr_schm_wtchlst`](#ivstr_schm_wtchlst) | Investor Scheme Watchlist | Schemes a user has saved to follow. Saving a scheme is not an order. | Existing (assumed columns) |
| [`job_lock`](#job_lock) | Job Lock | Makes sure only one copy of the API runs a background job at a time. | New in V12 |
| [`kyc_doc`](#kyc_doc) | KYC Document | Files collected for KYC, such as the selfie used to match the applicant with their identity photo. Only the storage location is kept here. | New in V7 |
| [`mndt`](#mndt) | Mandate | Standing permissions an investor gives the bank to debit SIP instalments automatically, by UPI AutoPay or eNACH. | New in V7 |
| [`mndt_hist`](#mndt_hist) | Mandate History | Earlier versions of mndt rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`mtl_fnd_schm`](#mtl_fnd_schm) | Mutual Fund Scheme | Mutual fund schemes. Each plan and option, such as Regular Growth, has its own AMFI code, so each is a separate row. | Existing (assumed columns) |
| [`nmne`](#nmne) | Nominee | People who receive the units of a folio if the investor dies, or the investor's choice not to name anyone. SEBI allows up to 3 nominees for each folio. | New in V7 |
| [`nmne_hist`](#nmne_hist) | Nominee History | Earlier versions of nmne rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`onbrd_appl`](#onbrd_appl) | Onboarding Application | KYC application an investor completes before the first investment: personal details, PAN, address and KYC status. | Existing (assumed columns) |
| [`onbrd_appl_hist`](#onbrd_appl_hist) | Onboarding Application History | Earlier versions of onbrd_appl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`onbrd_sts_hist`](#onbrd_sts_hist) | Onboarding Status History | Every status a KYC application has been through, with who changed it and when. | Existing (assumed columns) |
| [`ord`](#ord) | Order | Instructions from an investor to buy, start a SIP or redeem. An order changes holdings only after the fund house allots or redeems the units. | New in V8 |
| [`ord_hist`](#ord_hist) | Order History | Earlier versions of ord rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`ord_line`](#ord_line) | Order Line | One scheme within an order. Each line is sent to the exchange platform separately and has its own result. | New in V8 |
| [`ord_line_hist`](#ord_line_hist) | Order Line History | Earlier versions of ord_line rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`otp_chlng`](#otp_chlng) | OTP Challenge | One-time codes sent to confirm a registration, a sign-in, a password reset or an order. Only a hash of the code is kept. | New in V12 |
| [`prtnr_prfl`](#prtnr_prfl) | Partner Profile | Mutual fund distributors (MFDs) registered with AMFI, through whom investors buy regular plans. The app calls them advisors. | New in V5 |
| [`prtnr_prfl_hist`](#prtnr_prfl_hist) | Partner Profile History | Earlier versions of prtnr_prfl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`prtnr_pyout_stmt`](#prtnr_pyout_stmt) | Partner Payout Statement | Monthly statement of what a distributor is paid: their share of the commission, less fees and taxes. | New in V12 |
| [`prvdr_evnt`](#prvdr_evnt) | Provider Event | Notifications received from outside providers, such as KYC, payment and mandate updates, kept as received and processed once. | New in V7 |
| [`ptfl_snpsht`](#ptfl_snpsht) | Portfolio Snapshot | Cost and market value of each holding at the end of each day, used for portfolio charts. | New in V9 |
| [`pymt`](#pymt) | Payment | Money collected from an investor for an order or a SIP instalment. Redemption payouts are not recorded here. | New in V8 |
| [`pymt_hist`](#pymt_hist) | Payment History | Earlier versions of pymt rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`rfrsh_tkn`](#rfrsh_tkn) | Refresh Token | Tokens that keep a user signed in without asking for the password again. Each one is used once and then replaced. | Existing (assumed columns) |
| [`risk_ans_optn`](#risk_ans_optn) | Risk Answer Option | Answers an investor can choose for each risk question, with the points each one gives. | New in V12 |
| [`risk_asst_rtn`](#risk_asst_rtn) | Risk Asset Return | Yearly return assumed for each asset class when a goal proposal is worked out. It is an assumption, not a promise. | New in V12 |
| [`risk_mdl_ptfl`](#risk_mdl_ptfl) | Risk Model Portfolio | Which model portfolio is proposed for each risk tier and number of years to the goal. | New in V12 |
| [`risk_prfl`](#risk_prfl) | Risk Profile | Result of each risk questionnaire an investor has answered. Every result is kept and the newest one counts. | New in V12 |
| [`risk_ptfl_line`](#risk_ptfl_line) | Risk Portfolio Line | Fund categories in each model portfolio and the share each one gets. | New in V12 |
| [`risk_qstn`](#risk_qstn) | Risk Question | Questions of each version of the risk questionnaire. | New in V12 |
| [`risk_qstnr`](#risk_qstnr) | Risk Questionnaire | Versions of the risk questionnaire. The questions, scoring and portfolios of a version that has been used are never changed; a change is a new version. | New in V12 |
| [`risk_rskmtr_lmt`](#risk_rskmtr_lmt) | Risk Riskometer Limit | Most that an investor in each risk tier may hold in very high risk funds and in mid and small cap funds. | New in V12 |
| [`risk_tier_band`](#risk_tier_band) | Risk Tier Band | Range of scores that puts an investor in each risk tier. | New in V12 |
| [`rpt_file`](#rpt_file) | Report File | Reports prepared for an investor, such as the capital gains statement for tax filing and the account statement. | New in V9 |
| [`rt_lmt`](#rt_lmt) | Rate Limit | Counts of recent requests, shared by all copies of the API, used to slow down repeated attempts such as guessing a code. | New in V12 |
| [`schm_bmrk`](#schm_bmrk) | Scheme Benchmark | Benchmark index that each scheme's performance is measured against. | Existing (assumed columns) |
| [`schm_comm_rt`](#schm_comm_rt) | Scheme Commission Rate | Trail commission rate that the fund house pays the distributor for each scheme, over time. Applies to regular plans only. | New in V5 |
| [`schm_ctgry_mstr`](#schm_ctgry_mstr) | Scheme Category Master | SEBI scheme categories used to group and compare funds, such as Large Cap Fund or Liquid Fund. | Existing (assumed columns) |
| [`schm_doc`](#schm_doc) | Scheme Document | Official documents of each scheme, such as the scheme information document (SID), key information memorandum (KIM) and factsheet. | Existing (assumed columns) |
| [`schm_nav_hist`](#schm_nav_hist) | Scheme NAV History | Net asset value (NAV) of each scheme for every business day, as published by AMFI. Used to value holdings and draw charts. | Existing (assumed columns) |
| [`schm_perf_snpsht`](#schm_perf_snpsht) | Scheme Performance Snapshot | Past returns of each scheme over standard periods, calculated up to a given date. | Existing (assumed columns) |
| [`schm_rcmnd`](#schm_rcmnd) | Scheme Recommendation | Schemes the firm or a distributor chooses to feature in the app, with a note for investors. | New in V5 |
| [`shlf_rvw`](#shlf_rvw) | Shelf Review | Quarterly reviews of funds. Approving one makes its chosen funds the only ones that may be recommended. | New in V12 |
| [`sip_instl`](#sip_instl) | SIP Instalment | Each due instalment of a SIP and whether it was collected and units were allotted. | New in V8 |
| [`sip_instl_hist`](#sip_instl_hist) | SIP Instalment History | Earlier versions of sip_instl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`sip_plan`](#sip_plan) | SIP Plan | Systematic Investment Plans (SIPs): an instruction to invest a fixed amount in one scheme at regular intervals. | New in V8 |
| [`sip_plan_hist`](#sip_plan_hist) | SIP Plan History | Earlier versions of sip_plan rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`supp_cnvrs`](#supp_cnvrs) | Support Conversation | Support chats between a user and their distributor or the support team. | New in V6 |
| [`supp_msg`](#supp_msg) | Support Message | Individual messages in support chats and questions to the assistant. | New in V6 |
| [`tgt_alloc`](#tgt_alloc) | Target Allocation | Mix of asset classes an investor aims to hold, such as 60% equity and 40% debt. | New in V6 |
| [`txn`](#txn) | Transaction | Transactions confirmed by the fund house's registrar. This is the official record that holdings are worked out from. | New in V9 |
| [`txn_hist`](#txn_hist) | Transaction History | Earlier versions of txn rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`usr`](#usr) | User | Login account of everyone who uses the platform: investors, distributors, operations staff and administrators. Investment details are kept in the investor profile, not here. | Existing (assumed columns) |
| [`usr_cred`](#usr_cred) | User Credential | Password of each login account, stored only as a one-way hash. | Existing (assumed columns) |
| [`usr_hist`](#usr_hist) | User History | Earlier versions of usr rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. | New in V10 |
| [`usr_sess`](#usr_sess) | User Session | One row each time a user signs in on a device or browser. | Existing (assumed columns) |

## Columns

### amc_mstr

Asset management companies (AMCs), also called fund houses, whose schemes are offered. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `amc_mstr_id` | AMC Master Identifier | Unique number that identifies this AMC master row, assigned by the database. | BIGINT | Yes | PK |  |
| `amc_cd` | AMC Code | Short code that identifies the asset management company (AMC, or fund house). Unique. | VARCHAR(50) | Yes | Unique |  |
| `amc_nm` | AMC Name | Full name of the fund house. | VARCHAR(200) | Yes |  |  |
| `rta_cd` | RTA Code | Registrar and transfer agent (RTA) that keeps the fund house's folios and unit records: CAMS or KFintech. | VARCHAR(20) | No |  | CAMS, KFINTECH |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `actv_ind` | Active Indicator | True if the fund house is offered in the app. | BOOLEAN | Yes |  |  |

### amfi_src_rec_aud

Every line read from an AMFI NAV file and what was done with it, so that any NAV can be traced to its source. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `amfi_src_rec_aud_id` | AMFI Source Record Audit Identifier | Unique number that identifies this AMFI source record audit row, assigned by the database. | BIGINT | Yes | PK |  |
| `amfi_exec_id` | AMFI Execution Identifier | AMFI import run that read the line. | BIGINT | Yes | FK to amfi_sync_exec |  |
| `line_num` | Line Number | Line number in the AMFI file. | INTEGER | Yes |  |  |
| `raw_rec_txt` | Raw Record Text | Text of the line exactly as received. | TEXT | Yes |  |  |
| `otcm_cd` | Outcome Code | Whether the line was accepted, rejected or skipped. | VARCHAR(20) | Yes |  | ACCEPTED, REJECTED, SKIPPED |
| `err_msg_txt` | Error Message Text | Why the line was rejected or skipped. Empty if it was accepted. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### amfi_sync_exec

Details of each import of AMFI's daily NAV file. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `amfi_sync_exec_id` | AMFI Sync Execution Identifier | Unique number that identifies this AMFI sync execution row, assigned by the database. | BIGINT | Yes | PK |  |
| `exec_id` | Execution Identifier | General import run that this AMFI import belongs to. | BIGINT | No | FK to data_sync_exec |  |
| `src_url_txt` | Source URL Text | Web address the AMFI file was downloaded from. | VARCHAR(1000) | Yes |  |  |
| `src_chksum_txt` | Source Checksum Text | Checksum of the downloaded file, used to tell whether it has changed. | VARCHAR(64) | No |  |  |
| `nav_dt` | NAV Date | NAV date of the prices in the file. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### asstnt_topic

Approved questions and answers used by the Sakhi assistant in the app. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `asstnt_topic_id` | Assistant Topic Identifier | Unique number that identifies this assistant topic row, assigned by the database. | BIGINT | Yes | PK |  |
| `topic_cd` | Topic Code | Short code that identifies the topic. Unique for each language. | VARCHAR(80) | Yes | Unique (combined) |  |
| `lang_cd` | Language Code | Language of the answer: English (en), Hindi (hi) or Marathi (mr). | VARCHAR(5) | Yes | Unique (combined) | en, hi, mr |
| `kywd_txt` | Keyword Text | List of words in a question that lead the assistant to this answer. | TEXT[] | Yes |  |  |
| `ans_txt` | Answer Text | Approved answer the assistant gives. | TEXT | Yes |  |  |
| `actn_json` | Action JSON | Buttons shown with the answer, each with a label and the app screen it opens. | JSONB | Yes |  |  |
| `ofr_team_ind` | Offer Team Indicator | True if the assistant should also offer to connect the user to the team. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### aud_evnt

Permanent record of security and business actions, kept as evidence for audits and regulators. Rows are never deleted. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `aud_evnt_id` | Audit Event Identifier | Unique number that identifies this audit event row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User who performed the action. Empty if no user was signed in. | BIGINT | No | FK to usr |  |
| `evnt_typ_cd` | Event Type Code | Kind of action recorded, such as a sign-in or a change of details. | VARCHAR(80) | Yes |  |  |
| `otcm_cd` | Outcome Code | Whether the action succeeded or failed. | VARCHAR(20) | Yes |  | SUCCESS, FAILURE |
| `enty_typ_cd` | Entity Type Code | Kind of record the action affected, such as an order or a bank account. | VARCHAR(60) | No |  |  |
| `enty_id` | Entity Identifier | Identifier of the affected record, in the table named by the entity type. | BIGINT | No |  |  |
| `ip_addr` | IP Address | Internet address the action came from. | INET | No |  |  |
| `dtl_json` | Detail JSON | Extra details of the action. Must never hold PAN, Aadhaar, bank numbers, OTPs or tokens. | JSONB | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `actr_role_cd` | Actor Role Code | Role the user had when the action took place. | VARCHAR(32) | No |  |  |
| `usr_agnt_txt` | User Agent Text | Browser or app that sent the request. | TEXT | No |  |  |
| `st_hash` | State Hash | SHA-256 hash of what was saved by the action, to prove later that it has not been changed. | VARCHAR(128) | No |  |  |

### bmrk_idx_val

Daily closing value of each benchmark index, used to compare a scheme with its benchmark. New in V5.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `bmrk_idx_val_id` | Benchmark Index Value Identifier | Unique number that identifies this benchmark index value row, assigned by the database. | BIGINT | Yes | PK |  |
| `bmrk_cd` | Benchmark Code | Short code of the benchmark index. | VARCHAR(50) | Yes | Unique (combined) |  |
| `val_dt` | Value Date | Date of the index value. | DATE | Yes | Unique (combined) |  |
| `close_val` | Close Value | Value of the index at the close of that day. | NUMERIC(18,6) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### bnk_acct

Bank accounts registered by an investor. SIP and purchase money comes from them and redemption money is paid into them. New in V7.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `bnk_acct_id` | Bank Account Identifier | Unique number that identifies this bank account row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor who owns the account. Payments must come from the investor's own account. | BIGINT | Yes | FK to ivstr_prfl, Unique (combined) |  |
| `acct_num_encr_txt` | Account Number Encrypted Text | Bank account number, encrypted with AES-256-GCM. | TEXT | Yes |  |  |
| `acct_last_4_num` | Account Last 4 Number | Last four digits of the account number, for display. | VARCHAR(4) | Yes |  |  |
| `ifsc_cd` | IFSC Code | IFSC code that identifies the bank branch. | VARCHAR(11) | Yes |  |  |
| `bnk_nm` | Bank Name | Name of the bank. | VARCHAR(200) | No |  |  |
| `acct_typ_cd` | Account Type Code | Type of account: savings, current, or one of the two for NRIs, NRE (overseas income, freely sent abroad) and NRO (income earned in India). | VARCHAR(20) | Yes |  | SAVINGS, CURRENT, NRE, NRO |
| `vrfy_sts_cd` | Verification Status Code | Whether the account has been confirmed as belonging to the investor: pending, verified or failed. | VARCHAR(20) | Yes |  | PENDING, VERIFIED, FAILED |
| `nm_mtch_scr` | Name Match Score | How closely the name at the bank matched the investor's name, as reported by the provider. | NUMERIC(8,5) | No |  |  |
| `prm_ind` | Primary Indicator | True if this is the investor's default account for redemption payouts. Only one account can be. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `acct_hash` | Account Hash | Keyed one-way hash of the IFSC and account number, so an investor cannot add the same account twice. | VARCHAR(64) | No | Unique (combined) |  |
| `exch_sync_ts` | Exchange Sync Timestamp | When the account was last sent to the exchange platform. Empty if it has not been. | TIMESTAMPTZ | No |  |  |

### bnk_acct_hist

Earlier versions of bnk_acct rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `bnk_acct_hist_id` | Bank Account History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `bnk_acct_id` | Bank Account Identifier | Row of the main table (bnk_acct) that this old version belongs to. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who owns the account. Payments must come from the investor's own account. | BIGINT | Yes |  |  |
| `acct_num_encr_txt` | Account Number Encrypted Text | Value before the change. Bank account number, encrypted with AES-256-GCM. | TEXT | Yes |  |  |
| `acct_last_4_num` | Account Last 4 Number | Value before the change. Last four digits of the account number, for display. | VARCHAR(4) | Yes |  |  |
| `ifsc_cd` | IFSC Code | Value before the change. IFSC code that identifies the bank branch. | VARCHAR(11) | Yes |  |  |
| `bnk_nm` | Bank Name | Value before the change. Name of the bank. | VARCHAR(200) | No |  |  |
| `acct_typ_cd` | Account Type Code | Value before the change. Type of account: savings, current, or one of the two for NRIs, NRE (overseas income, freely sent abroad) and NRO (income earned in India). | VARCHAR(20) | Yes |  |  |
| `vrfy_sts_cd` | Verification Status Code | Value before the change. Whether the account has been confirmed as belonging to the investor: pending, verified or failed. | VARCHAR(20) | Yes |  |  |
| `nm_mtch_scr` | Name Match Score | Value before the change. How closely the name at the bank matched the investor's name, as reported by the provider. | NUMERIC(8,5) | No |  |  |
| `prm_ind` | Primary Indicator | Value before the change. True if this is the investor's default account for redemption payouts. Only one account can be. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `acct_hash` | Account Hash | Value before the change. Keyed one-way hash of the IFSC and account number, so an investor cannot add the same account twice. | VARCHAR(64) | No |  |  |
| `exch_sync_ts` | Exchange Sync Timestamp | Value before the change. When the account was last sent to the exchange platform. Empty if it has not been. | TIMESTAMPTZ | No |  |  |

### bse_rqst

Every call made to the BSE StAR MF exchange platform, with what was sent and received, kept as evidence if an order is disputed. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `bse_rqst_id` | BSE Request Identifier | Unique number that identifies this BSE Request row, assigned by the database. | BIGINT | Yes | PK |  |
| `corr_id` | Correlation Identifier | Our own identifier for the call, also written to the logs. | VARCHAR(40) | Yes | Unique |  |
| `svc_nm` | Service Name | Part of the platform that was called. | VARCHAR(32) | Yes |  |  |
| `oper_nm` | Operation Name | Operation that was asked for, such as placing an order. | VARCHAR(64) | Yes |  |  |
| `ref_num` | Reference Number | Our reference for the order, client or mandate the call was about. | VARCHAR(64) | No |  |  |
| `url_txt` | URL Text | Address that was called. | VARCHAR(255) | Yes |  |  |
| `sts_cd` | Status Code | Result of the call: sent, ok, failed, or unknown when no clear reply came back. | VARCHAR(20) | Yes |  | SENT, OK, FAILED, UNKNOWN |
| `http_sts_num` | HTTP Status Number | HTTP status number of the reply. Empty if there was no reply. | INTEGER | No |  |  |
| `rqst_encr_txt` | Request Encrypted Text | What was sent, encrypted because it contains personal details. | TEXT | Yes |  |  |
| `resp_encr_txt` | Response Encrypted Text | What came back, encrypted. Empty if there was no reply. | TEXT | No |  |  |
| `err_txt` | Error Text | What went wrong. Empty if nothing did. | VARCHAR(255) | No |  |  |
| `dur_ms_cnt` | Duration Millisecond Count | How long the call took, in milliseconds. | INTEGER | No |  |  |
| `fnsh_ts` | Finished Timestamp | When the reply came back or the call was given up. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### clbk_rqst

Requests from investors or visitors for a phone call at a chosen time. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `clbk_rqst_id` | Callback Request Identifier | Unique number that identifies this callback request row, assigned by the database. | BIGINT | Yes | PK |  |
| `ref_num` | Reference Number | Reference number of the request, shown to the user. Unique. | VARCHAR(40) | Yes | Unique |  |
| `usr_id` | User Identifier | User who asked for the call. Empty if they were not signed in. | BIGINT | No | FK to usr |  |
| `mob_num` | Mobile Number | Number to call. Required if the person was not signed in. | VARCHAR(16) | No |  |  |
| `topic_txt` | Topic Text | What the person wants to talk about. | VARCHAR(200) | Yes |  |  |
| `slot_strt_ts` | Slot Start Timestamp | Start of the time slot chosen for the call. | TIMESTAMPTZ | Yes |  |  |
| `slot_end_ts` | Slot End Timestamp | End of the time slot chosen for the call. | TIMESTAMPTZ | Yes |  |  |
| `sts_cd` | Status Code | Progress of the request: requested, assigned, completed or cancelled. | VARCHAR(20) | Yes |  | REQUESTED, ASSIGNED, COMPLETED, CANCELLED |
| `asgn_to_usr_id` | Assigned To User Identifier | Staff member or distributor who will make the call. Empty until assigned. | BIGINT | No | FK to usr |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `slot_txt` | Slot Text | Time slot in words, as the person saw it when choosing. | VARCHAR(120) | No |  |  |

### cmplnc_alrt

Situations that the compliance team must look at, such as an order riskier than the investor's profile. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `cmplnc_alrt_id` | Compliance Alert Identifier | Unique number that identifies this compliance alert row, assigned by the database. | BIGINT | Yes | PK |  |
| `alrt_typ_cd` | Alert Type Code | What was noticed, such as a risk mismatch or a redemption soon after a bank account change. | VARCHAR(40) | Yes |  | RISK_MISMATCH, CHURN_SWITCH_UNDER_12M, REDEMPTION_POST_BANK_CHANGE, AML_HIGH_VALUE, PARTNER_REGISTRATION_LAPSE, CHANNEL_CONFLICT_ATTEMPT |
| `svrty_cd` | Severity Code | How serious it is: low, medium, high or critical. | VARCHAR(20) | Yes |  | LOW, MEDIUM, HIGH, CRITICAL |
| `ivstr_id` | Investor Identifier | Investor the alert is about. Empty if it is not about one investor. | BIGINT | No | FK to ivstr_prfl |  |
| `prtnr_id` | Partner Identifier | Distributor the alert is about. Empty if it is not about one. | BIGINT | No | FK to prtnr_prfl |  |
| `ord_line_id` | Order Line Identifier | Order line the alert is about. Empty if it is not about an order. | BIGINT | No | FK to ord_line |  |
| `dtl_json` | Detail JSON | Facts behind the alert. Never PAN, Aadhaar or bank numbers. | JSONB | Yes |  |  |
| `rvw_by_usr_id` | Review By User Identifier | Staff member who reviewed the alert. Empty until someone does. | BIGINT | No | FK to usr |  |
| `rslv_note_txt` | Resolved Note Text | What was decided and why. | TEXT | No |  |  |
| `sts_cd` | Status Code | Progress of the review: open, investigating, resolved or reported to the principal officer. | VARCHAR(20) | Yes |  | OPEN, INVESTIGATING, RESOLVED, REPORTED_TO_PO |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### cnsnt_rec

Proof of each consent a user gave, refused or withdrew, with the wording version and time. Rows are only added, never changed. New in V7.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `cnsnt_rec_id` | Consent Record Identifier | Unique number that identifies this consent record row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User who gave, refused or withdrew consent. | BIGINT | Yes | FK to usr |  |
| `prps_cd` | Purpose Code | What the consent is for, such as KYC or marketing. | VARCHAR(80) | Yes |  |  |
| `txt_ver_cd` | Text Version Code | Version of the consent wording the user saw. | VARCHAR(40) | Yes |  |  |
| `gvn_ind` | Given Indicator | True if consent was given. False if it was refused or withdrawn. | BOOLEAN | Yes |  |  |
| `ip_addr` | IP Address | Internet address the choice was made from. | INET | No |  |  |
| `gvn_ts` | Given Timestamp | When consent was given. | TIMESTAMPTZ | No |  |  |
| `wthdr_ts` | Withdrawn Timestamp | When consent was withdrawn. Empty if it was not. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `usr_agnt_txt` | User Agent Text | Browser or app used to give the answer. | TEXT | No |  |  |

### cntnt_item

Articles and fixed pages shown in the app, such as investor education, terms of use and the privacy policy, by language and version. New in V5.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `cntnt_item_id` | Content Item Identifier | Unique number that identifies this content item row, assigned by the database. | BIGINT | Yes | PK |  |
| `item_typ_cd` | Item Type Code | Whether the item is an article or a fixed page, such as the terms of use. | VARCHAR(20) | Yes | Unique (combined) | ARTICLE, PAGE |
| `slug_txt` | Slug Text | Short readable name that identifies the item in links, such as privacy-policy. | VARCHAR(120) | Yes | Unique (combined) |  |
| `lang_cd` | Language Code | Language of the text: English (en), Hindi (hi) or Marathi (mr). | VARCHAR(5) | Yes | Unique (combined) | en, hi, mr |
| `ttl_txt` | Title Text | Title shown to users. | VARCHAR(300) | Yes |  |  |
| `smry_txt` | Summary Text | Short summary shown in lists. | VARCHAR(1000) | No |  |  |
| `icon_cd` | Icon Code | Icon shown next to the item in the app. | VARCHAR(60) | No |  |  |
| `body_json` | Body JSON | Main text. For articles, a list of sections, each with a heading and body. | JSONB | Yes |  |  |
| `cntnt_ver_num` | Content Version Number | Version of the published text. A change is saved as a new version so that earlier legal text is kept. | INTEGER | Yes | Unique (combined) |  |
| `publ_ts` | Published Timestamp | When this version was published. Empty while it is a draft. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### data_prvdr_mstr

Outside sources that scheme and NAV data is imported from, such as AMFI. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `data_prvdr_mstr_id` | Data Provider Master Identifier | Unique number that identifies this data provider master row, assigned by the database. | BIGINT | Yes | PK |  |
| `prvdr_cd` | Provider Code | Short code that identifies the data provider. Unique. | VARCHAR(50) | Yes | Unique |  |
| `prvdr_nm` | Provider Name | Name of the data provider. | VARCHAR(200) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### data_qlty_issu

Problems found in imported data, such as a missing NAV or an unknown scheme, kept until they are resolved. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `data_qlty_issu_id` | Data Quality Issue Identifier | Unique number that identifies this data quality issue row, assigned by the database. | BIGINT | Yes | PK |  |
| `exec_id` | Execution Identifier | Import run in which the problem was found. | BIGINT | Yes | FK to data_sync_exec |  |
| `svrty_cd` | Severity Code | How serious the problem is: information, warning or error. | VARCHAR(20) | Yes |  | INFO, WARNING, ERROR |
| `issu_cd` | Issue Code | Short code for the kind of problem. | VARCHAR(80) | Yes |  |  |
| `rec_key_txt` | Record Key Text | Key that identifies the affected record, such as its AMFI code. | VARCHAR(200) | No |  |  |
| `dtl_txt` | Detail Text | Description of the problem. | TEXT | No |  |  |
| `rslv_ts` | Resolved Timestamp | When the problem was resolved. Empty while it is open. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### data_sync_exec

One row for each run of an import job, with its result and record counts. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `data_sync_exec_id` | Data Sync Execution Identifier | Unique number that identifies this data sync execution row, assigned by the database. | BIGINT | Yes | PK |  |
| `job_id` | Job Identifier | Import job that was run. | BIGINT | Yes | FK to data_sync_job |  |
| `sts_cd` | Status Code | Result of the run: running, success, partial or failed. | VARCHAR(20) | Yes |  | RUNNING, SUCCESS, PARTIAL, FAILED |
| `strt_ts` | Start Timestamp | When the run started. | TIMESTAMPTZ | Yes |  |  |
| `fnsh_ts` | Finished Timestamp | When the run finished. Empty while it is running. | TIMESTAMPTZ | No |  |  |
| `read_rec_cnt` | Read Record Count | Number of records read from the provider. | INTEGER | Yes |  |  |
| `wrtn_rec_cnt` | Written Record Count | Number of records saved to the database. | INTEGER | Yes |  |  |
| `rej_rec_cnt` | Rejection Record Count | Number of records rejected because of problems. | INTEGER | Yes |  |  |
| `err_msg_txt` | Error Message Text | Error that stopped or affected the run. Empty if there was none. | TEXT | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### data_sync_job

Scheduled jobs that import data from each provider, such as the daily NAV import. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `data_sync_job_id` | Data Sync Job Identifier | Unique number that identifies this data sync job row, assigned by the database. | BIGINT | Yes | PK |  |
| `prvdr_id` | Provider Identifier | Data provider the job imports from. | BIGINT | Yes | FK to data_prvdr_mstr |  |
| `job_cd` | Job Code | Short code that identifies the import job. Unique. | VARCHAR(80) | Yes | Unique |  |
| `sched_exprsn_txt` | Schedule Expression Text | When the job runs, written as a schedule expression. | VARCHAR(100) | No |  |  |
| `enbl_ind` | Enabled Indicator | True if the job may run on its schedule. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### exch_clnt

Investor's registration with an exchange platform, such as BSE StAR MF. Its client code is needed for every order sent there. New in V8.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `exch_clnt_id` | Exchange Client Identifier | Unique number that identifies this exchange client row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor the client code belongs to. For a joint client, the first holder. | BIGINT | Yes | FK to ivstr_prfl |  |
| `exch_cd` | Exchange Code | Exchange platform that the code is for: BSE StAR MF or NSE's mutual fund platform. | VARCHAR(20) | Yes | Unique (combined) | BSE_STAR_MF, NSE_MF |
| `clnt_cd` | Client Code | Unique client code (UCC) of the investor on that platform. It must be sent with every order. Unique on each platform. | VARCHAR(20) | Yes | Unique (combined) |  |
| `hldg_mode_cd` | Holding Mode Code | Mode of holding registered for this code. SINGLE: one holder. JOINT: all holders must approve. ANYONE_OR_SURVIVOR: any one holder can act. | VARCHAR(20) | Yes |  | SINGLE, JOINT, ANYONE_OR_SURVIVOR |
| `sts_cd` | Status Code | State of the registration with the platform: pending, active, rejected or inactive. Orders can be sent only when it is ACTIVE. | VARCHAR(20) | Yes |  | PENDING, ACTIVE, REJECTED, INACTIVE |
| `rej_rsn_txt` | Rejection Reason Text | Reason the platform gave for rejecting the registration. Empty if it was not rejected. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### exch_clnt_hist

Earlier versions of exch_clnt rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `exch_clnt_hist_id` | Exchange Client History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `exch_clnt_id` | Exchange Client Identifier | Row of the main table (exch_clnt) that this old version belongs to. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor the client code belongs to. For a joint client, the first holder. | BIGINT | Yes |  |  |
| `exch_cd` | Exchange Code | Value before the change. Exchange platform that the code is for: BSE StAR MF or NSE's mutual fund platform. | VARCHAR(20) | Yes |  |  |
| `clnt_cd` | Client Code | Value before the change. Unique client code (UCC) of the investor on that platform. It must be sent with every order. Unique on each platform. | VARCHAR(20) | Yes |  |  |
| `hldg_mode_cd` | Holding Mode Code | Value before the change. Mode of holding registered for this code. SINGLE: one holder. JOINT: all holders must approve. ANYONE_OR_SURVIVOR: any one holder can act. | VARCHAR(20) | Yes |  |  |
| `sts_cd` | Status Code | Value before the change. State of the registration with the platform: pending, active, rejected or inactive. Orders can be sent only when it is ACTIVE. | VARCHAR(20) | Yes |  |  |
| `rej_rsn_txt` | Rejection Reason Text | Value before the change. Reason the platform gave for rejecting the registration. Empty if it was not rejected. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fmly_grp

Families whose members' portfolios can be viewed together. Each investor still owns their own folios. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fmly_grp_id` | Family Group Identifier | Unique number that identifies this family group row, assigned by the database. | BIGINT | Yes | PK |  |
| `fmly_grp_nm` | Family Group Name | Name of the family group, as shown in the app. | VARCHAR(120) | Yes |  |  |
| `prm_ivstr_id` | Primary Investor Identifier | Investor who heads the family group. | BIGINT | Yes | FK to ivstr_prfl |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fmly_grp_mbr

Members of each family group and whether each one has agreed to share their portfolio. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fmly_grp_mbr_id` | Family Group Member Identifier | Unique number that identifies this family group member row, assigned by the database. | BIGINT | Yes | PK |  |
| `fmly_grp_id` | Family Group Identifier | Family group the member belongs to. | BIGINT | Yes | FK to fmly_grp, Unique (combined) |  |
| `ivstr_id` | Investor Identifier | Investor who is the member. | BIGINT | Yes | FK to ivstr_prfl, Unique (combined) |  |
| `dspl_nm` | Display Name | Member's name as shown to the family. | VARCHAR(120) | Yes |  |  |
| `rltn_cd` | Relationship Code | Member's relationship to the head of the family, such as spouse or parent. | VARCHAR(40) | Yes |  |  |
| `accs_sts_cd` | Access Status Code | Whether the member lets the family see their portfolio. Data may be shown only when GRANTED. | VARCHAR(20) | Yes |  | INVITED, GRANTED, REVOKED |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fmly_grp_mbr_hist

Earlier versions of fmly_grp_mbr rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fmly_grp_mbr_hist_id` | Family Group Member History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `fmly_grp_mbr_id` | Family Group Member Identifier | Row of the main table (fmly_grp_mbr) that this old version belongs to. | BIGINT | Yes |  |  |
| `fmly_grp_id` | Family Group Identifier | Value before the change. Family group the member belongs to. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who is the member. | BIGINT | Yes |  |  |
| `dspl_nm` | Display Name | Value before the change. Member's name as shown to the family. | VARCHAR(120) | Yes |  |  |
| `rltn_cd` | Relationship Code | Value before the change. Member's relationship to the head of the family, such as spouse or parent. | VARCHAR(40) | Yes |  |  |
| `accs_sts_cd` | Access Status Code | Value before the change. Whether the member lets the family see their portfolio. Data may be shown only when GRANTED. | VARCHAR(20) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_fact

Figures about a fund that no free source publishes, such as how long its manager has been in charge. Loaded from a sheet for now. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_fact_id` | Fund Fact Identifier | Unique number that identifies this fund fact row, assigned by the database. | BIGINT | Yes | PK |  |
| `amfi_cd` | AMFI Code | AMFI code of the fund. | VARCHAR(32) | Yes | Unique |  |
| `fact_json` | Fact JSON | The figures, by name. | JSONB | Yes |  |  |
| `src_nm` | Source Name | Where the figures came from. | VARCHAR(255) | Yes |  |  |
| `as_of_dt` | As Of Date | Date the figures are for. | DATE | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_scr

Score of every fund in a review, including those that failed, so a decision can be explained later. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_scr_id` | Fund Score Identifier | Unique number that identifies this fund score row, assigned by the database. | BIGINT | Yes | PK |  |
| `rvw_id` | Review Identifier | Review the score belongs to. | BIGINT | Yes | FK to shlf_rvw |  |
| `amfi_cd` | AMFI Code | AMFI code of the fund. Empty if the fund could not be matched. | VARCHAR(32) | No |  |  |
| `fnd_nm` | Fund Name | Name of the fund, as in the source file. | VARCHAR(255) | Yes |  |  |
| `ctgry_nm` | Category Name | AMFI's name for the fund's category. | VARCHAR(64) | Yes |  |  |
| `mdl_cd` | Model Code | Whether the fund was scored as equity or as debt. | VARCHAR(20) | Yes |  | EQUITY, DEBT |
| `msr_json` | Measure JSON | Figure found for each measure. | JSONB | Yes |  |  |
| `pctl_json` | Percentile JSON | How the fund compares with its category on each measure, where 100 is the best. | JSONB | Yes |  |  |
| `fail_json` | Failure JSON | Minimums the fund did not meet. | JSONB | Yes |  |  |
| `tot_scr` | Total Score | Total score from 0 to 100. Empty if a figure is missing. | NUMERIC(5,2) | No |  |  |
| `ctgry_rank_num` | Category Rank Number | Place among the funds of its category that meet every minimum. Empty if the fund does not. | INTEGER | No |  |  |
| `on_shlf_ind` | On Shelf Indicator | True if the fund was chosen for the recommended list. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_scr_ctgry

SEBI fund categories that are scored, and the benchmark for each. A category that is not listed is not scored. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_scr_ctgry_id` | Fund Score Category Identifier | Unique number that identifies this fund score category row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the scoring rules. | INTEGER | Yes | FK to fnd_scr_ver, Unique (combined) |  |
| `ctgry_nm` | Category Name | AMFI's name for the category. | VARCHAR(64) | Yes | Unique (combined) |  |
| `mdl_cd` | Model Code | Whether the category is scored as equity or as debt. | VARCHAR(20) | Yes |  | EQUITY, DEBT |
| `bmrk_json` | Benchmark JSON | Indices in the benchmark and the share of each, adding up to 1. Empty for debt. | JSONB | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_scr_fctr

What makes up a fund's score and how much each part counts. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_scr_fctr_id` | Fund Score Factor Identifier | Unique number that identifies this fund score factor row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the scoring rules. | INTEGER | Yes | FK to fnd_scr_ver, Unique (combined) |  |
| `mdl_cd` | Model Code | Whether the factor is for equity funds or debt funds. | VARCHAR(20) | Yes | Unique (combined) | EQUITY, DEBT |
| `msr_cd` | Measure Code | What is measured, such as the Sortino ratio. | VARCHAR(32) | Yes | Unique (combined) |  |
| `wght_pct` | Weight Percent | How much the factor counts. The weights of a model add up to 100. | NUMERIC(8,5) | Yes |  |  |
| `low_is_bttr_ind` | Low Is Better Indicator | True if a lower figure is better, as with cost. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_scr_fltr

Minimums a fund must meet to be recommended. A fund without the figure fails too. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_scr_fltr_id` | Fund Score Filter Identifier | Unique number that identifies this fund score filter row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the scoring rules. | INTEGER | Yes | FK to fnd_scr_ver, Unique (combined) |  |
| `mdl_cd` | Model Code | Whether the minimum is for equity funds or debt funds. | VARCHAR(20) | Yes | Unique (combined) | EQUITY, DEBT |
| `msr_cd` | Measure Code | What is measured: track record in years, AUM in crore rupees, or manager tenure in years. | VARCHAR(32) | Yes | Unique (combined) |  |
| `min_val` | Minimum Value | Lowest figure that passes, in the measure's own unit. | NUMERIC(18,2) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_scr_idx

Index fund whose returns stand in for an index while bmrk_idx_val has no values for that index. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_scr_idx_id` | Fund Score Index Identifier | Unique number that identifies this fund score index row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the scoring rules. | INTEGER | Yes | FK to fnd_scr_ver, Unique (combined) |  |
| `bmrk_cd` | Benchmark Code | Code of the index, as in bmrk_idx_val. | VARCHAR(32) | Yes | Unique (combined) |  |
| `stnd_in_amfi_cd` | Stand In AMFI Code | AMFI code of the fund that stands in. It is a Direct plan, so it may not be in mtl_fnd_schm. | VARCHAR(32) | Yes |  |  |
| `stnd_in_fnd_nm` | Stand In Fund Name | Name of the fund that stands in. | VARCHAR(255) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### fnd_scr_ver

Versions of the rules used to score funds for the recommended list. A version that has been used is never changed; a change is a new version. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `fnd_scr_ver_id` | Fund Score Version Identifier | Unique number that identifies this fund score version row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version number, which the other fund score tables refer to. | INTEGER | Yes | Unique |  |
| `sts_cd` | Status Code | Whether the version is a draft, the one in use, or retired. | VARCHAR(20) | Yes |  | DRAFT, ACTIVE, RETIRED |
| `min_cvrg_pct` | Minimum Coverage Percent | Share of the total weight that needs real figures before a fund gets a score. | NUMERIC(8,5) | Yes |  |  |
| `shlf_size_cnt` | Shelf Size Count | Most funds that can be recommended in one category. | INTEGER | Yes |  |  |
| `min_shlf_scr` | Minimum Shelf Score | Lowest score a recommended fund may have. Empty for no minimum. | INTEGER | No |  |  |
| `chpst_ter_pct` | Cheapest TER Percent | A fund's cost (TER) must be among the cheapest this percent of its category. Empty for no such rule. | NUMERIC(8,5) | No |  |  |
| `shlf_vld_mo_cnt` | Shelf Valid Month Count | How many months an approved list of funds lasts. | INTEGER | Yes |  |  |
| `fact_max_age_dy_cnt` | Fact Maximum Age Day Count | Figures older than this many days are not used. | INTEGER | Yes |  |  |
| `risk_free_amfi_cd` | Risk Free AMFI Code | AMFI code of the fund whose returns stand for the risk-free rate. | VARCHAR(32) | Yes |  |  |
| `note_txt` | Note Text | What changed in this version. | VARCHAR(255) | No |  |  |
| `apprv_by_nm` | Approval By Name | Name of the person who approved it. Empty until it is approved. | VARCHAR(255) | No |  |  |
| `actv_ts` | Active Timestamp | When the version came into use. Empty until then. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### folio

Account an investor holds with a fund house. One folio can hold several of that fund house's schemes. New in V9.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `folio_id` | Folio Identifier | Unique number that identifies this folio row, assigned by the database. | BIGINT | Yes | PK |  |
| `folio_num` | Folio Number | Account number the fund house gives the investor. Unique within a fund house. | VARCHAR(40) | Yes | Unique (combined) |  |
| `amc_id` | AMC Identifier | Fund house that issued the folio. | BIGINT | Yes | FK to amc_mstr, Unique (combined) |  |
| `ivstr_id` | Investor Identifier | Investor who holds the folio. For a joint folio, the first holder. | BIGINT | Yes | FK to ivstr_prfl |  |
| `hldg_mode_cd` | Holding Mode Code | Mode of holding. SINGLE: one holder. JOINT: all holders must approve. ANYONE_OR_SURVIVOR: any one holder can act. | VARCHAR(20) | Yes |  | SINGLE, JOINT, ANYONE_OR_SURVIVOR |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `prtnr_id` | Partner Identifier | Distributor recorded on the folio. Empty if there is none. | BIGINT | No | FK to prtnr_prfl |  |

### folio_hist

Earlier versions of folio rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `folio_hist_id` | Folio History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `folio_id` | Folio Identifier | Row of the main table (folio) that this old version belongs to. | BIGINT | Yes |  |  |
| `folio_num` | Folio Number | Value before the change. Account number the fund house gives the investor. Unique within a fund house. | VARCHAR(40) | Yes |  |  |
| `amc_id` | AMC Identifier | Value before the change. Fund house that issued the folio. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who holds the folio. For a joint folio, the first holder. | BIGINT | Yes |  |  |
| `hldg_mode_cd` | Holding Mode Code | Value before the change. Mode of holding. SINGLE: one holder. JOINT: all holders must approve. ANYONE_OR_SURVIVOR: any one holder can act. | VARCHAR(20) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `prtnr_id` | Partner Identifier | Value before the change. Distributor recorded on the folio. Empty if there is none. | BIGINT | No |  |  |

### folio_hldr

Second and third holders of a joint folio. The first holder is kept on the folio itself. New in V9.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `folio_hldr_id` | Folio Holder Identifier | Unique number that identifies this folio holder row, assigned by the database. | BIGINT | Yes | PK |  |
| `folio_id` | Folio Identifier | Joint folio this person holds. | BIGINT | Yes | FK to folio, Unique (combined) |  |
| `hldr_seq_num` | Holder Sequence Number | Position of the holder: 2 for the second holder, 3 for the third. The first holder is on the folio itself. | SMALLINT | Yes | Unique (combined) |  |
| `ivstr_id` | Investor Identifier | Investor profile of this holder. Empty if they do not use this app. | BIGINT | No | FK to ivstr_prfl |  |
| `full_nm` | Full Name | Holder's full name, as on the PAN record. | VARCHAR(200) | Yes |  |  |
| `brth_dt` | Birth Date | Holder's date of birth. | DATE | No |  |  |
| `pan_encr_txt` | PAN Encrypted Text | Holder's PAN, encrypted with AES-256-GCM. | TEXT | No |  |  |
| `pan_last_4_num` | PAN Last 4 Number | Last four characters of the holder's PAN, for display. | VARCHAR(4) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### folio_hldr_hist

Earlier versions of folio_hldr rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `folio_hldr_hist_id` | Folio Holder History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `folio_hldr_id` | Folio Holder Identifier | Row of the main table (folio_hldr) that this old version belongs to. | BIGINT | Yes |  |  |
| `folio_id` | Folio Identifier | Value before the change. Joint folio this person holds. | BIGINT | Yes |  |  |
| `hldr_seq_num` | Holder Sequence Number | Value before the change. Position of the holder: 2 for the second holder, 3 for the third. The first holder is on the folio itself. | SMALLINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor profile of this holder. Empty if they do not use this app. | BIGINT | No |  |  |
| `full_nm` | Full Name | Value before the change. Holder's full name, as on the PAN record. | VARCHAR(200) | Yes |  |  |
| `brth_dt` | Birth Date | Value before the change. Holder's date of birth. | DATE | No |  |  |
| `pan_encr_txt` | PAN Encrypted Text | Value before the change. Holder's PAN, encrypted with AES-256-GCM. | TEXT | No |  |  |
| `pan_last_4_num` | PAN Last 4 Number | Value before the change. Last four characters of the holder's PAN, for display. | VARCHAR(4) | No |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |

### goal

Financial goals an investor is saving for, such as education or retirement, with the amount and year. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `goal_id` | Goal Identifier | Unique number that identifies this goal row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor who set the goal. | BIGINT | Yes | FK to ivstr_prfl |  |
| `goal_typ_cd` | Goal Type Code | Kind of goal, such as education, home or retirement. | VARCHAR(40) | No |  |  |
| `goal_nm` | Goal Name | Name the investor gave the goal. | VARCHAR(120) | Yes |  |  |
| `curr_amt` | Current Amount | What the goal would cost today, in rupees, before inflation. It is not the amount saved so far. | NUMERIC(18,2) | No |  |  |
| `tgt_amt` | Target Amount | Amount needed in the target year, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `tgt_yr` | Target Year | Calendar year the money is needed. | SMALLINT | Yes |  |  |
| `infl_pct` | Inflation Percent | Yearly rise in prices assumed when turning today's cost into the target amount, in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_pct` | Return Percent | Yearly return assumed for the investments, in percent. An assumption, not a promised return. | NUMERIC(8,5) | No |  |  |
| `reqd_mo_sip_amt` | Required Monthly SIP Amount | Monthly SIP needed to reach the target amount at the assumed return, in rupees. | NUMERIC(18,2) | No |  |  |
| `sts_cd` | Status Code | Whether the goal is active, achieved or closed. | VARCHAR(20) | Yes |  | ACTIVE, ACHIEVED, CLOSED |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `yr_cnt` | Year Count | Number of years from setting the goal to its target year. | INTEGER | No |  |  |

### goal_plan_line

Schemes chosen for a goal and the share of the goal's investment that goes to each. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `goal_plan_line_id` | Goal Plan Line Identifier | Unique number that identifies this goal plan line row, assigned by the database. | BIGINT | Yes | PK |  |
| `goal_id` | Goal Identifier | Goal this plan line belongs to. | BIGINT | Yes | FK to goal |  |
| `schm_id` | Scheme Identifier | Scheme to invest in for the goal. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `shr_pct` | Share Percent | Share of the goal's investment that goes to this scheme, in percent. A goal's current lines must add up to 100. | NUMERIC(8,5) | Yes |  |  |
| `set_by_usr_id` | Set By User Identifier | User who chose this line. Empty means it is the system default. | BIGINT | No | FK to usr |  |
| `vld_from_dt` | Valid From Date | First date the line applies. | DATE | Yes |  |  |
| `vld_to_dt` | Valid To Date | Last date the line applies. Empty means it is current. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### hldg

Units an investor holds now in each scheme of a folio, worked out from confirmed transactions. New in V9.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `hldg_id` | Holding Identifier | Unique number that identifies this holding row, assigned by the database. | BIGINT | Yes | PK |  |
| `folio_id` | Folio Identifier | Folio the units are held in. | BIGINT | Yes | FK to folio, Unique (combined) |  |
| `schm_id` | Scheme Identifier | Scheme the units belong to. | BIGINT | Yes | FK to mtl_fnd_schm, Unique (combined) |  |
| `unt_qty` | Unit Quantity | Balance units: the number of units held now. | NUMERIC(18,4) | Yes |  |  |
| `cost_amt` | Cost Amount | Cost of the units still held, in rupees. On a redemption, the oldest units are treated as sold first (FIFO) and their cost is taken off. | NUMERIC(18,2) | Yes |  |  |
| `avg_nav_amt` | Average NAV Amount | Average cost of one unit still held, in rupees: the cost divided by the units held. | NUMERIC(18,6) | No |  |  |
| `xirr_pct` | XIRR Percent | Yearly return on the holding, allowing for the date and size of every investment and withdrawal (XIRR), in percent. | NUMERIC(8,5) | No |  |  |
| `last_txn_dt` | Last Transaction Date | Date of the latest transaction in the holding. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `mkt_val_amt` | Market Value Amount | Value of the units at the last NAV, in rupees. | NUMERIC(18,2) | No |  |  |
| `last_nav_amt` | Last NAV Amount | NAV used for that value. | NUMERIC(18,6) | No |  |  |
| `last_sync_ts` | Last Sync Timestamp | When the holding was last worked out. | TIMESTAMPTZ | No |  |  |

### ivstr_exch_prfl

What an exchange platform needs to know about an investor beyond KYC: occupation, income, address and FATCA answers. One row for each investor. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ivstr_exch_prfl_id` | Investor Exchange Profile Identifier | Unique number that identifies this investor exchange profile row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor these answers belong to. | BIGINT | Yes | FK to ivstr_prfl, Unique |  |
| `ocptn_cd` | Occupation Code | Investor's occupation. | VARCHAR(20) | Yes |  | BUSINESS, SERVICE, PROFESSIONAL, AGRICULTURE, RETIRED, HOUSEWIFE, STUDENT, OTHER |
| `incm_slab_cd` | Income Slab Code | Band the investor's yearly income falls in. | VARCHAR(20) | Yes |  | BELOW_1_LAKH, 1_TO_5_LAKH, 5_TO_10_LAKH, 10_TO_25_LAKH, 25_LAKH_TO_1_CRORE, ABOVE_1_CRORE |
| `wlth_src_cd` | Wealth Source Code | Where the investor's money mainly comes from. | VARCHAR(20) | Yes |  | SALARY, BUSINESS_INCOME, GIFT, ANCESTRAL_PROPERTY, RENTAL_INCOME, PRIZE_MONEY, ROYALTY, OTHER |
| `pep_sts_cd` | PEP Status Code | Whether the investor is a politically exposed person (PEP), or related to one. | VARCHAR(10) | Yes |  | NO, YES, RELATIVE |
| `brth_plc_nm` | Birth Place Name | Town or city of birth, asked for FATCA. | VARCHAR(40) | Yes |  |  |
| `brth_ctry_cd` | Birth Country Code | Country of birth, as an ISO 3166 code. | VARCHAR(2) | Yes |  |  |
| `tax_rsdnc_ctry_cd` | Tax Residency Country Code | Country where the investor pays tax, as an ISO 3166 code. | VARCHAR(2) | Yes |  |  |
| `addr_line_1_txt` | Address Line 1 Text | First line of the address, within the exchange's 40-character limit. | VARCHAR(40) | Yes |  |  |
| `addr_line_2_txt` | Address Line 2 Text | Second line of the address. | VARCHAR(40) | No |  |  |
| `addr_line_3_txt` | Address Line 3 Text | Third line of the address. | VARCHAR(40) | No |  |  |
| `city_nm` | City Name | City of the address. | VARCHAR(35) | Yes |  |  |
| `st_cd` | State Code | Exchange's 2-letter code for the state. | VARCHAR(2) | Yes |  |  |
| `pstl_cd` | Postal Code | PIN code of the address. | VARCHAR(6) | Yes |  |  |
| `ctry_cd` | Country Code | Country of the address, as an ISO 3166 code. | VARCHAR(2) | Yes |  |  |
| `ckyc_num` | CKYC Number | Investor's number in the Central KYC registry. Empty if it is not known. | VARCHAR(14) | No |  |  |
| `fatca_cnfrm_ts` | FATCA Confirmed Timestamp | When the investor confirmed the FATCA and tax residency answers. | TIMESTAMPTZ | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### ivstr_prfl

Investor who owns the investments: identity confirmed by KYC, tax status, assigned distributor and app preferences. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ivstr_prfl_id` | Investor Profile Identifier | Unique number that identifies this investor profile row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | Login account of the investor. One profile per user. | BIGINT | Yes | FK to usr, Unique |  |
| `full_nm` | Full Name | Investor's full name, as verified by KYC. Empty until then. | VARCHAR(200) | No |  |  |
| `brth_dt` | Birth Date | Investor's date of birth, as verified by KYC. Empty until then. | DATE | No |  |  |
| `gndr_cd` | Gender Code | Investor's gender, as verified by KYC. | VARCHAR(20) | No |  |  |
| `tax_sts_cd` | Tax Status Code | Tax category of the investor, such as resident individual, NRI, minor or HUF. It affects how gains are taxed and which bank accounts may be used. | VARCHAR(40) | No |  |  |
| `prtnr_id` | Partner Identifier | Distributor the investor is mapped to, shown as the advisor. Empty if none is assigned. | BIGINT | No | FK to prtnr_prfl |  |
| `nxt_rvw_dt` | Next Review Date | Date of the next portfolio review with the distributor. | DATE | No |  |  |
| `lang_cd` | Language Code | Language the investor chose for the app: English (en), Hindi (hi) or Marathi (mr). | VARCHAR(5) | Yes |  | en, hi, mr |
| `theme_cd` | Theme Code | Colour theme the investor chose for the app: light, dark or rose. | VARCHAR(10) | Yes |  | light, dark, rose |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `chnl_tag_cd` | Channel Tag Code | How the investor came to us, such as directly or through a distributor. | VARCHAR(64) | No |  |  |
| `pan_hash` | PAN Hash | Keyed one-way hash of the PAN. Unique, so one PAN cannot have two investor profiles. | VARCHAR(64) | No | Unique |  |
| `kra_sts_cd` | KRA Status Code | Investor's status at the KYC registration agency (KRA). | VARCHAR(20) | Yes |  | VALIDATED, REGISTERED, ON_HOLD, REJECTED, NOT_CHECKED |
| `pep_ind` | PEP Indicator | True if the investor is a politically exposed person (PEP). | BOOLEAN | Yes |  |  |
| `vuln_ind` | Vulnerable Indicator | True if the investor needs extra care, for example because of age. | BOOLEAN | Yes |  |  |

### ivstr_prfl_hist

Earlier versions of ivstr_prfl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ivstr_prfl_hist_id` | Investor Profile History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `ivstr_prfl_id` | Investor Profile Identifier | Row of the main table (ivstr_prfl) that this old version belongs to. | BIGINT | Yes |  |  |
| `usr_id` | User Identifier | Value before the change. Login account of the investor. One profile per user. | BIGINT | Yes |  |  |
| `full_nm` | Full Name | Value before the change. Investor's full name, as verified by KYC. Empty until then. | VARCHAR(200) | No |  |  |
| `brth_dt` | Birth Date | Value before the change. Investor's date of birth, as verified by KYC. Empty until then. | DATE | No |  |  |
| `gndr_cd` | Gender Code | Value before the change. Investor's gender, as verified by KYC. | VARCHAR(20) | No |  |  |
| `tax_sts_cd` | Tax Status Code | Value before the change. Tax category of the investor, such as resident individual, NRI, minor or HUF. It affects how gains are taxed and which bank accounts may be used. | VARCHAR(40) | No |  |  |
| `prtnr_id` | Partner Identifier | Value before the change. Distributor the investor is mapped to, shown as the advisor. Empty if none is assigned. | BIGINT | No |  |  |
| `nxt_rvw_dt` | Next Review Date | Value before the change. Date of the next portfolio review with the distributor. | DATE | No |  |  |
| `lang_cd` | Language Code | Value before the change. Language the investor chose for the app: English (en), Hindi (hi) or Marathi (mr). | VARCHAR(5) | Yes |  |  |
| `theme_cd` | Theme Code | Value before the change. Colour theme the investor chose for the app: light, dark or rose. | VARCHAR(10) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `chnl_tag_cd` | Channel Tag Code | Value before the change. How the investor came to us, such as directly or through a distributor. | VARCHAR(64) | No |  |  |
| `pan_hash` | PAN Hash | Value before the change. Keyed one-way hash of the PAN. Unique, so one PAN cannot have two investor profiles. | VARCHAR(64) | No |  |  |
| `kra_sts_cd` | KRA Status Code | Value before the change. Investor's status at the KYC registration agency (KRA). | VARCHAR(20) | No |  |  |
| `pep_ind` | PEP Indicator | Value before the change. True if the investor is a politically exposed person (PEP). | BOOLEAN | No |  |  |
| `vuln_ind` | Vulnerable Indicator | Value before the change. True if the investor needs extra care, for example because of age. | BOOLEAN | No |  |  |

### ivstr_schm_wtchlst

Schemes a user has saved to follow. Saving a scheme is not an order. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ivstr_schm_wtchlst_id` | Investor Scheme Watchlist Identifier | Unique number that identifies this investor scheme watchlist row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User who saved the scheme. | BIGINT | Yes | FK to usr, Unique (combined) |  |
| `schm_id` | Scheme Identifier | Scheme that was saved. | BIGINT | Yes | FK to mtl_fnd_schm, Unique (combined) |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### job_lock

Makes sure only one copy of the API runs a background job at a time. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `job_lock_id` | Job Lock Identifier | Unique number that identifies this job lock row, assigned by the database. | BIGINT | Yes | PK |  |
| `job_nm` | Job Name | Name of the background job. | VARCHAR(64) | Yes | Unique |  |
| `lock_untl_ts` | Lock Until Timestamp | Until when the job is reserved. After that another copy of the API may run it. | TIMESTAMPTZ | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### kyc_doc

Files collected for KYC, such as the selfie used to match the applicant with their identity photo. Only the storage location is kept here. New in V7.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `kyc_doc_id` | KYC Document Identifier | Unique number that identifies this KYC document row, assigned by the database. | BIGINT | Yes | PK |  |
| `appl_id` | Application Identifier | KYC application the file belongs to. | BIGINT | Yes | FK to onbrd_appl |  |
| `doc_typ_cd` | Document Type Code | Kind of file. Only selfies are stored at present. | VARCHAR(30) | Yes |  |  |
| `strg_key_txt` | Storage Key Text | Location of the file in encrypted storage. The file itself is not in the database. | VARCHAR(500) | Yes |  |  |
| `sha256_hash` | SHA256 Hash | SHA-256 fingerprint of the file, used to detect changes to it. | VARCHAR(64) | Yes |  |  |
| `mtch_scr` | Match Score | How closely the selfie matched the applicant's identity photo, as reported by the provider. | NUMERIC(8,5) | No |  |  |
| `del_aftr_dt` | Delete After Date | Date after which the file should be deleted. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### mndt

Standing permissions an investor gives the bank to debit SIP instalments automatically, by UPI AutoPay or eNACH. New in V7.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `mndt_id` | Mandate Identifier | Unique number that identifies this mandate row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor who gave the mandate. | BIGINT | Yes | FK to ivstr_prfl |  |
| `bnk_acct_id` | Bank Account Identifier | Bank account that will be debited. | BIGINT | Yes | FK to bnk_acct |  |
| `mndt_typ_cd` | Mandate Type Code | How the permission was set up: UPI AutoPay (approved in a UPI app) or eNACH (approved through the bank). | VARCHAR(20) | Yes |  | UPI_AUTOPAY, ENACH |
| `prvdr_ref_num` | Provider Reference Number | Mandate number given by the payment provider or exchange platform. | VARCHAR(200) | No |  |  |
| `umrn_num` | UMRN Number | Unique Mandate Reference Number (UMRN) that the NACH system gives each mandate. Empty for UPI AutoPay. | VARCHAR(40) | No | Unique |  |
| `max_amt` | Maximum Amount | Most that can be debited at one time, in rupees. It is a ceiling, not the SIP amount, and should leave room for step-ups. | NUMERIC(18,2) | Yes |  |  |
| `vld_from_dt` | Valid From Date | First date the mandate can be used. | DATE | No |  |  |
| `vld_to_dt` | Valid To Date | Last date the mandate can be used. Empty means no end date. | DATE | No |  |  |
| `sts_cd` | Status Code | State of the mandate. Only an ACTIVE mandate may be used for a SIP. | VARCHAR(20) | Yes |  | PENDING, ACTIVE, PAUSED, REJECTED, CANCELLED, EXPIRED |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `auth_url_txt` | Authorisation URL Text | Page where the investor approves the mandate. Empty once it is not needed. | VARCHAR(1024) | No |  |  |

### mndt_hist

Earlier versions of mndt rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `mndt_hist_id` | Mandate History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `mndt_id` | Mandate Identifier | Row of the main table (mndt) that this old version belongs to. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who gave the mandate. | BIGINT | Yes |  |  |
| `bnk_acct_id` | Bank Account Identifier | Value before the change. Bank account that will be debited. | BIGINT | Yes |  |  |
| `mndt_typ_cd` | Mandate Type Code | Value before the change. How the permission was set up: UPI AutoPay (approved in a UPI app) or eNACH (approved through the bank). | VARCHAR(20) | Yes |  |  |
| `prvdr_ref_num` | Provider Reference Number | Value before the change. Mandate number given by the payment provider or exchange platform. | VARCHAR(200) | No |  |  |
| `umrn_num` | UMRN Number | Value before the change. Unique Mandate Reference Number (UMRN) that the NACH system gives each mandate. Empty for UPI AutoPay. | VARCHAR(40) | No |  |  |
| `max_amt` | Maximum Amount | Value before the change. Most that can be debited at one time, in rupees. It is a ceiling, not the SIP amount, and should leave room for step-ups. | NUMERIC(18,2) | Yes |  |  |
| `vld_from_dt` | Valid From Date | Value before the change. First date the mandate can be used. | DATE | No |  |  |
| `vld_to_dt` | Valid To Date | Value before the change. Last date the mandate can be used. Empty means no end date. | DATE | No |  |  |
| `sts_cd` | Status Code | Value before the change. State of the mandate. Only an ACTIVE mandate may be used for a SIP. | VARCHAR(20) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `auth_url_txt` | Authorisation URL Text | Value before the change. Page where the investor approves the mandate. Empty once it is not needed. | VARCHAR(1024) | No |  |  |

### mtl_fnd_schm

Mutual fund schemes. Each plan and option, such as Regular Growth, has its own AMFI code, so each is a separate row. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `mtl_fnd_schm_id` | Mutual Fund Scheme Identifier | Unique number that identifies this mutual fund scheme row, assigned by the database. | BIGINT | Yes | PK |  |
| `amc_id` | AMC Identifier | Fund house that runs the scheme. | BIGINT | Yes | FK to amc_mstr |  |
| `ctgry_id` | Category Identifier | Category the scheme belongs to. | BIGINT | No | FK to schm_ctgry_mstr |  |
| `amfi_cd` | AMFI Code | Scheme code published by AMFI in its daily NAV file. Unique for each plan and option. | VARCHAR(20) | Yes | Unique |  |
| `grwth_isin_cd` | Growth ISIN Code | ISIN of the growth or IDCW payout option. AMFI publishes both in one field. | VARCHAR(12) | No |  |  |
| `rinvst_isin_cd` | Reinvestment ISIN Code | ISIN of the IDCW reinvestment option. Empty if there is none. | VARCHAR(12) | No |  |  |
| `schm_nm` | Scheme Name | Full name of the scheme. | VARCHAR(300) | Yes |  |  |
| `sctgry_nm` | Subcategory Name | More detailed category within the main category. | VARCHAR(100) | No |  |  |
| `plan_typ_cd` | Plan Type Code | DIRECT is bought from the fund house without a distributor. REGULAR is bought through a distributor, who earns trail commission. | VARCHAR(20) | No |  | DIRECT, REGULAR |
| `optn_typ_cd` | Option Type Code | GROWTH keeps profits invested. IDCW (income distribution cum capital withdrawal, earlier called dividend) may pay some out. | VARCHAR(20) | No |  | GROWTH, IDCW |
| `risk_lvl_cd` | Risk Level Code | Scheme's level on SEBI's Risk-o-meter: low, low to moderate, moderate, moderately high, high or very high. | VARCHAR(30) | No |  |  |
| `expn_ratio_pct` | Expense Ratio Percent | Total expense ratio (TER): the scheme's yearly costs as a percentage of its net assets. Already taken out of the NAV. Regular plans cost more because it includes the distributor's commission. | NUMERIC(8,5) | No |  |  |
| `exit_load_txt` | Exit Load Text | Exit load in words: the charge taken from the redemption amount when units are sold within a set period. | VARCHAR(500) | No |  |  |
| `aum_amt` | AUM Amount | Assets under management (AUM): total market value of everything the scheme holds, in rupees. | NUMERIC(18,2) | No |  |  |
| `min_sip_amt` | Minimum SIP Amount | Smallest SIP instalment the scheme accepts, in rupees. | NUMERIC(18,2) | No |  |  |
| `min_lmpsm_amt` | Minimum Lumpsum Amount | Smallest one-time investment the scheme accepts, in rupees. | NUMERIC(18,2) | No |  |  |
| `fnd_mgr_nm` | Fund Manager Name | Name of the scheme's fund manager or managers. | VARCHAR(200) | No |  |  |
| `lnch_dt` | Launch Date | Date the scheme was launched. | DATE | No |  |  |
| `ltst_nav_amt` | Latest NAV Amount | Most recent net asset value (NAV), the price of one unit, in rupees. | NUMERIC(18,6) | No |  |  |
| `ltst_nav_dt` | Latest NAV Date | Date of the most recent NAV. | DATE | No |  |  |
| `brws_grp_nm` | Browse Group Name | Group the scheme is listed under when browsing funds in the app. | VARCHAR(60) | No |  |  |
| `prch_alwd_ind` | Purchase Allowed Indicator | True if the scheme accepts new purchases now. False until exchange or fund house scheme data confirms it. | BOOLEAN | Yes |  |  |
| `sip_alwd_ind` | SIP Allowed Indicator | True if the scheme accepts new SIP registrations now. False until exchange or fund house scheme data confirms it. | BOOLEAN | Yes |  |  |
| `exch_schm_cd` | Exchange Scheme Code | Code of the scheme in the exchange platform's scheme master, such as BSE StAR MF. Sent with each order. It differs from the AMFI code. | VARCHAR(50) | No |  |  |
| `ctoff_tm` | Cutoff Time | Purchase cut-off time, in Indian time: normally 15:00, or 13:30 for liquid and overnight funds. The NAV applied to a purchase also depends on when the fund house receives the money. | TIME | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `invst_obj_txt` | Invested Objective Text | What the scheme aims to do, as published by the fund house. | TEXT | No |  |  |
| `dtl_src_cd` | Detail Source Code | Where the details that are not in AMFI's file came from. MOCK means the figures are made up. | VARCHAR(64) | No |  |  |
| `dtl_updt_ts` | Detail Updated Timestamp | When those details were last updated. | TIMESTAMPTZ | No |  |  |
| `exit_load_json` | Exit Load JSON | Exit load as data, for calculations. Empty until a provider supplies it. | JSONB | No |  |  |
| `actv_ind` | Active Indicator | True if the scheme is offered in the app. | BOOLEAN | Yes |  |  |

### nmne

People who receive the units of a folio if the investor dies, or the investor's choice not to name anyone. SEBI allows up to 3 nominees for each folio. New in V7.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `nmne_id` | Nominee Identifier | Unique number that identifies this nominee row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor who named the nominee or opted out. For a joint folio, all holders must agree to the nomination. | BIGINT | Yes | FK to ivstr_prfl |  |
| `folio_id` | Folio Identifier | Folio the nomination is for. Empty means it is the investor's default, used for folios without a nomination of their own. | BIGINT | No | FK to folio |  |
| `nmne_seq_num` | Nominee Sequence Number | Position of the nominee on the form, from 1 to 3. Any units left over after sharing go to nominee 1. Empty for an opt-out. | SMALLINT | No |  |  |
| `full_nm` | Full Name | Nominee's full name. SEBI requires it. Empty for an opt-out. | VARCHAR(200) | No |  |  |
| `rltn_cd` | Relationship Code | Nominee's relationship to the investor, such as spouse or child. SEBI requires it. | VARCHAR(40) | No |  |  |
| `minor_ind` | Minor Indicator | True if the nominee was under 18 when named. A date of birth is then required. | BOOLEAN | Yes |  |  |
| `brth_dt` | Birth Date | Nominee's date of birth. Required if the nominee is a minor. | DATE | No |  |  |
| `shr_pct` | Share Percent | Share of the units the nominee would receive, in percent. Optional: if no shares are given, they are equal. If given, the folio's shares must add up to 100. | NUMERIC(8,5) | No |  |  |
| `grdn_nm` | Guardian Name | Name of the guardian of a minor nominee. Optional under SEBI's rules. | VARCHAR(200) | No |  |  |
| `mob_num` | Mobile Number | Nominee's mobile number, or the guardian's if the nominee is a minor. Optional. | VARCHAR(16) | No |  |  |
| `email_addr` | Email Address | Nominee's email address, or the guardian's if the nominee is a minor. Optional. | VARCHAR(254) | No |  |  |
| `id_doc_typ_cd` | Identifier Document Type Code | Identity document given for the nominee, or for the guardian of a minor: PAN, Aadhaar, driving licence or passport. Optional. | VARCHAR(20) | No |  | PAN, AADHAAR, DRIVING_LICENCE, PASSPORT |
| `id_doc_num_encr_txt` | Identifier Document Number Encrypted Text | Number of that identity document, encrypted with AES-256-GCM. For Aadhaar, only the last four digits may be stored. | TEXT | No |  |  |
| `opt_out_ind` | Opt Out Indicator | True if the investor declared that they do not want to name a nominee. The row then has no nominee details. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `grdn_pan_last_4_num` | Guardian PAN Last 4 Number | Last 4 characters of the guardian's PAN. | VARCHAR(4) | No |  |  |
| `pan_last_4_num` | PAN Last 4 Number | Last 4 characters of the nominee's PAN, for display. | VARCHAR(4) | No |  |  |
| `rmv_ts` | Removed Timestamp | When the nominee was replaced. Empty for a current nominee. | TIMESTAMPTZ | No |  |  |

### nmne_hist

Earlier versions of nmne rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `nmne_hist_id` | Nominee History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `nmne_id` | Nominee Identifier | Row of the main table (nmne) that this old version belongs to. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who named the nominee or opted out. For a joint folio, all holders must agree to the nomination. | BIGINT | Yes |  |  |
| `folio_id` | Folio Identifier | Value before the change. Folio the nomination is for. Empty means it is the investor's default, used for folios without a nomination of their own. | BIGINT | No |  |  |
| `nmne_seq_num` | Nominee Sequence Number | Value before the change. Position of the nominee on the form, from 1 to 3. Any units left over after sharing go to nominee 1. Empty for an opt-out. | SMALLINT | No |  |  |
| `full_nm` | Full Name | Value before the change. Nominee's full name. SEBI requires it. Empty for an opt-out. | VARCHAR(200) | No |  |  |
| `rltn_cd` | Relationship Code | Value before the change. Nominee's relationship to the investor, such as spouse or child. SEBI requires it. | VARCHAR(40) | No |  |  |
| `minor_ind` | Minor Indicator | Value before the change. True if the nominee was under 18 when named. A date of birth is then required. | BOOLEAN | Yes |  |  |
| `brth_dt` | Birth Date | Value before the change. Nominee's date of birth. Required if the nominee is a minor. | DATE | No |  |  |
| `shr_pct` | Share Percent | Value before the change. Share of the units the nominee would receive, in percent. Optional: if no shares are given, they are equal. If given, the folio's shares must add up to 100. | NUMERIC(8,5) | No |  |  |
| `grdn_nm` | Guardian Name | Value before the change. Name of the guardian of a minor nominee. Optional under SEBI's rules. | VARCHAR(200) | No |  |  |
| `mob_num` | Mobile Number | Value before the change. Nominee's mobile number, or the guardian's if the nominee is a minor. Optional. | VARCHAR(16) | No |  |  |
| `email_addr` | Email Address | Value before the change. Nominee's email address, or the guardian's if the nominee is a minor. Optional. | VARCHAR(254) | No |  |  |
| `id_doc_typ_cd` | Identifier Document Type Code | Value before the change. Identity document given for the nominee, or for the guardian of a minor: PAN, Aadhaar, driving licence or passport. Optional. | VARCHAR(20) | No |  |  |
| `id_doc_num_encr_txt` | Identifier Document Number Encrypted Text | Value before the change. Number of that identity document, encrypted with AES-256-GCM. For Aadhaar, only the last four digits may be stored. | TEXT | No |  |  |
| `opt_out_ind` | Opt Out Indicator | Value before the change. True if the investor declared that they do not want to name a nominee. The row then has no nominee details. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `grdn_pan_last_4_num` | Guardian PAN Last 4 Number | Value before the change. Last 4 characters of the guardian's PAN. | VARCHAR(4) | No |  |  |
| `pan_last_4_num` | PAN Last 4 Number | Value before the change. Last 4 characters of the nominee's PAN, for display. | VARCHAR(4) | No |  |  |
| `rmv_ts` | Removed Timestamp | Value before the change. When the nominee was replaced. Empty for a current nominee. | TIMESTAMPTZ | No |  |  |

### onbrd_appl

KYC application an investor completes before the first investment: personal details, PAN, address and KYC status. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `onbrd_appl_id` | Onboarding Application Identifier | Unique number that identifies this onboarding application row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User who is applying. | BIGINT | Yes | FK to usr |  |
| `appl_ref_num` | Application Reference Number | Reference number of the KYC application, shown to the applicant and support staff. Unique. | VARCHAR(40) | Yes | Unique |  |
| `sts_cd` | Status Code | Stage of the application in our own onboarding process. Starts as DRAFT. | VARCHAR(40) | Yes |  |  |
| `full_nm` | Full Name | Applicant's full name, as on the PAN record. | VARCHAR(200) | No |  |  |
| `brth_dt` | Birth Date | Applicant's date of birth. | DATE | No |  |  |
| `gndr_cd` | Gender Code | Applicant's gender. | VARCHAR(20) | No |  |  |
| `addr_line_1_txt` | Address Line 1 Text | First line of the applicant's address. | VARCHAR(200) | No |  |  |
| `addr_line_2_txt` | Address Line 2 Text | Second line of the applicant's address, if any. | VARCHAR(200) | No |  |  |
| `city_nm` | City Name | City of the applicant's address. | VARCHAR(100) | No |  |  |
| `st_nm` | State Name | State of the applicant's address. | VARCHAR(100) | No |  |  |
| `pstl_cd` | Postal Code | Six-digit PIN code of the applicant's address. | VARCHAR(6) | No |  |  |
| `tax_sts_cd` | Tax Status Code | Tax category of the applicant, such as resident individual, NRI, minor or HUF. Reported to the exchange platform and the registrar. | VARCHAR(40) | No |  |  |
| `pan_encr_txt` | PAN Encrypted Text | Applicant's Permanent Account Number (PAN), the main identifier for mutual fund KYC, encrypted with AES-256-GCM. | TEXT | No |  |  |
| `pan_last_4_num` | PAN Last 4 Number | Last four characters of the PAN, for display. | VARCHAR(4) | No |  |  |
| `sbmt_ts` | Submitted Timestamp | When the applicant submitted the application. Empty until then. | TIMESTAMPTZ | No |  |  |
| `kyc_sts_cd` | KYC Status Code | Step the applicant has reached in KYC. The exchange platform asks for the investor's KYC status with every order. | VARCHAR(30) | Yes |  | NOT_STARTED, OTP_SENT, SELFIE_REQUIRED, READY_TO_SUBMIT, UNDER_REVIEW, COMPLETED, REJECTED |
| `adhr_last_4_num` | Aadhaar Last 4 Number | Last four digits of the Aadhaar number, for display. The full number is never stored. | VARCHAR(4) | No |  |  |
| `dtl_src_cd` | Detail Source Code | Where the applicant's details came from, such as a KYC provider or the applicant. | VARCHAR(40) | No |  |  |
| `prvdr_sess_ref_num` | Provider Session Reference Number | KYC provider's reference for this applicant's verification session. | VARCHAR(200) | No |  |  |
| `rej_rsn_txt` | Rejection Reason Text | Why the application was rejected. Empty if it was not. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `pan_hash` | PAN Hash | Keyed one-way hash of the PAN, used to find a PAN that is already in use without decrypting it. | VARCHAR(64) | No |  |  |
| `otp_sent_to_txt` | OTP Sent To Text | Masked mobile number that the Aadhaar code was sent to. | VARCHAR(32) | No |  |  |
| `otp_attmpt_cnt` | OTP Attempt Count | Number of times an Aadhaar code has been entered. | INTEGER | Yes |  |  |
| `dtl_encr_txt` | Detail Encrypted Text | Identity details returned by the KYC provider, encrypted. | TEXT | No |  |  |
| `dcd_ts` | Decided Timestamp | When KYC was completed or rejected. Empty until then. | TIMESTAMPTZ | No |  |  |

### onbrd_appl_hist

Earlier versions of onbrd_appl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `onbrd_appl_hist_id` | Onboarding Application History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `onbrd_appl_id` | Onboarding Application Identifier | Row of the main table (onbrd_appl) that this old version belongs to. | BIGINT | Yes |  |  |
| `usr_id` | User Identifier | Value before the change. User who is applying. | BIGINT | Yes |  |  |
| `appl_ref_num` | Application Reference Number | Value before the change. Reference number of the KYC application, shown to the applicant and support staff. Unique. | VARCHAR(40) | Yes |  |  |
| `sts_cd` | Status Code | Value before the change. Stage of the application in our own onboarding process. Starts as DRAFT. | VARCHAR(40) | Yes |  |  |
| `full_nm` | Full Name | Value before the change. Applicant's full name, as on the PAN record. | VARCHAR(200) | No |  |  |
| `brth_dt` | Birth Date | Value before the change. Applicant's date of birth. | DATE | No |  |  |
| `gndr_cd` | Gender Code | Value before the change. Applicant's gender. | VARCHAR(20) | No |  |  |
| `addr_line_1_txt` | Address Line 1 Text | Value before the change. First line of the applicant's address. | VARCHAR(200) | No |  |  |
| `addr_line_2_txt` | Address Line 2 Text | Value before the change. Second line of the applicant's address, if any. | VARCHAR(200) | No |  |  |
| `city_nm` | City Name | Value before the change. City of the applicant's address. | VARCHAR(100) | No |  |  |
| `st_nm` | State Name | Value before the change. State of the applicant's address. | VARCHAR(100) | No |  |  |
| `pstl_cd` | Postal Code | Value before the change. Six-digit PIN code of the applicant's address. | VARCHAR(6) | No |  |  |
| `tax_sts_cd` | Tax Status Code | Value before the change. Tax category of the applicant, such as resident individual, NRI, minor or HUF. Reported to the exchange platform and the registrar. | VARCHAR(40) | No |  |  |
| `pan_encr_txt` | PAN Encrypted Text | Value before the change. Applicant's Permanent Account Number (PAN), the main identifier for mutual fund KYC, encrypted with AES-256-GCM. | TEXT | No |  |  |
| `pan_last_4_num` | PAN Last 4 Number | Value before the change. Last four characters of the PAN, for display. | VARCHAR(4) | No |  |  |
| `sbmt_ts` | Submitted Timestamp | Value before the change. When the applicant submitted the application. Empty until then. | TIMESTAMPTZ | No |  |  |
| `kyc_sts_cd` | KYC Status Code | Value before the change. Step the applicant has reached in KYC. The exchange platform asks for the investor's KYC status with every order. | VARCHAR(30) | Yes |  |  |
| `adhr_last_4_num` | Aadhaar Last 4 Number | Value before the change. Last four digits of the Aadhaar number, for display. The full number is never stored. | VARCHAR(4) | No |  |  |
| `dtl_src_cd` | Detail Source Code | Value before the change. Where the applicant's details came from, such as a KYC provider or the applicant. | VARCHAR(40) | No |  |  |
| `prvdr_sess_ref_num` | Provider Session Reference Number | Value before the change. KYC provider's reference for this applicant's verification session. | VARCHAR(200) | No |  |  |
| `rej_rsn_txt` | Rejection Reason Text | Value before the change. Why the application was rejected. Empty if it was not. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `pan_hash` | PAN Hash | Value before the change. Keyed one-way hash of the PAN, used to find a PAN that is already in use without decrypting it. | VARCHAR(64) | No |  |  |
| `otp_sent_to_txt` | OTP Sent To Text | Value before the change. Masked mobile number that the Aadhaar code was sent to. | VARCHAR(32) | No |  |  |
| `otp_attmpt_cnt` | OTP Attempt Count | Value before the change. Number of times an Aadhaar code has been entered. | INTEGER | No |  |  |
| `dtl_encr_txt` | Detail Encrypted Text | Value before the change. Identity details returned by the KYC provider, encrypted. | TEXT | No |  |  |
| `dcd_ts` | Decided Timestamp | Value before the change. When KYC was completed or rejected. Empty until then. | TIMESTAMPTZ | No |  |  |

### onbrd_sts_hist

Every status a KYC application has been through, with who changed it and when. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `onbrd_sts_hist_id` | Onboarding Status History Identifier | Unique number that identifies this onboarding status history row, assigned by the database. | BIGINT | Yes | PK |  |
| `appl_id` | Application Identifier | KYC application whose status changed. | BIGINT | Yes | FK to onbrd_appl |  |
| `from_sts_cd` | From Status Code | Status before the change. Empty for the first status. | VARCHAR(40) | No |  |  |
| `to_sts_cd` | To Status Code | Status after the change. | VARCHAR(40) | Yes |  |  |
| `chg_by_usr_id` | Changed By User Identifier | User who changed the status. Empty if the system changed it. | BIGINT | No | FK to usr |  |
| `rmrk_txt` | Remark Text | Note explaining the change. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### ord

Instructions from an investor to buy, start a SIP or redeem. An order changes holdings only after the fund house allots or redeems the units. New in V8.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ord_id` | Order Identifier | Unique number that identifies this order row, assigned by the database. | BIGINT | Yes | PK |  |
| `ref_num` | Reference Number | Order reference number, shown to the investor. Unique. | VARCHAR(40) | Yes | Unique |  |
| `ivstr_id` | Investor Identifier | Investor who placed the order. | BIGINT | Yes | FK to ivstr_prfl, Unique (combined) |  |
| `prtnr_id` | Partner Identifier | Distributor whose ARN the order is placed under, and who earns the trail commission. Empty if there is none. | BIGINT | No | FK to prtnr_prfl |  |
| `exch_clnt_id` | Exchange Client Identifier | Client code the order is sent under. Empty until the investor is registered with the exchange platform; required before sending. | BIGINT | No | FK to exch_clnt |  |
| `euin_num` | EUIN Number | EUIN of the salesperson who dealt with this order, copied here so that it stays the same if the distributor's EUIN changes later. | VARCHAR(10) | No |  |  |
| `euin_decl_ind` | EUIN Declaration Indicator | EUIN declaration sent to the exchange. True if an EUIN is given; it is then required. False if the order is placed without one. | BOOLEAN | Yes |  |  |
| `ord_typ_cd` | Order Type Code | LUMPSUM is a one-time purchase, SIP starts regular instalments, and REDEMPTION sells units back to the fund house. | VARCHAR(20) | Yes |  | SIP, LUMPSUM, REDEMPTION |
| `goal_id` | Goal Identifier | Goal the order is for. Empty if it is not linked to a goal. | BIGINT | No | FK to goal |  |
| `tot_amt` | Total Amount | Total value of all the lines in the order, in rupees. Empty for a redemption by units until the NAV is known. | NUMERIC(18,2) | No |  |  |
| `sts_cd` | Status Code | Progress of the whole order: pending, processing, successful or failed. | VARCHAR(20) | Yes |  | PENDING, PROCESSING, SUCCESSFUL, FAILED |
| `otp_vrfy_ts` | OTP Verification Timestamp | When the investor approved the order with a one-time password (two-factor authentication). | TIMESTAMPTZ | No |  |  |
| `idmpt_key_txt` | Idempotency Key Text | Unique key sent with the request, so that a retry does not create a second order. | VARCHAR(100) | Yes | Unique (combined) |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `frst_dbt_dt` | First Debit Date | Date money is first taken for the order. Empty for a redemption. | DATE | No |  |  |
| `expct_pyout_dt` | Expected Payout Date | Date a redemption should reach the bank account. Empty for other orders. | DATE | No |  |  |
| `otp_chlng_id` | OTP Challenge Identifier | Code that confirmed the order. One code confirms one order. | BIGINT | No | FK to otp_chlng, Unique |  |
| `rqst_hash` | Request Hash | Hash of the order's contents, so a repeated request with different contents is refused. | VARCHAR(64) | No |  |  |

### ord_hist

Earlier versions of ord rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ord_hist_id` | Order History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `ord_id` | Order Identifier | Row of the main table (ord) that this old version belongs to. | BIGINT | Yes |  |  |
| `ref_num` | Reference Number | Value before the change. Order reference number, shown to the investor. Unique. | VARCHAR(40) | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who placed the order. | BIGINT | Yes |  |  |
| `prtnr_id` | Partner Identifier | Value before the change. Distributor whose ARN the order is placed under, and who earns the trail commission. Empty if there is none. | BIGINT | No |  |  |
| `exch_clnt_id` | Exchange Client Identifier | Value before the change. Client code the order is sent under. Empty until the investor is registered with the exchange platform; required before sending. | BIGINT | No |  |  |
| `euin_num` | EUIN Number | Value before the change. EUIN of the salesperson who dealt with this order, copied here so that it stays the same if the distributor's EUIN changes later. | VARCHAR(10) | No |  |  |
| `euin_decl_ind` | EUIN Declaration Indicator | Value before the change. EUIN declaration sent to the exchange. True if an EUIN is given; it is then required. False if the order is placed without one. | BOOLEAN | Yes |  |  |
| `ord_typ_cd` | Order Type Code | Value before the change. LUMPSUM is a one-time purchase, SIP starts regular instalments, and REDEMPTION sells units back to the fund house. | VARCHAR(20) | Yes |  |  |
| `goal_id` | Goal Identifier | Value before the change. Goal the order is for. Empty if it is not linked to a goal. | BIGINT | No |  |  |
| `tot_amt` | Total Amount | Value before the change. Total value of all the lines in the order, in rupees. Empty for a redemption by units until the NAV is known. | NUMERIC(18,2) | No |  |  |
| `sts_cd` | Status Code | Value before the change. Progress of the whole order: pending, processing, successful or failed. | VARCHAR(20) | Yes |  |  |
| `otp_vrfy_ts` | OTP Verification Timestamp | Value before the change. When the investor approved the order with a one-time password (two-factor authentication). | TIMESTAMPTZ | No |  |  |
| `idmpt_key_txt` | Idempotency Key Text | Value before the change. Unique key sent with the request, so that a retry does not create a second order. | VARCHAR(100) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `frst_dbt_dt` | First Debit Date | Value before the change. Date money is first taken for the order. Empty for a redemption. | DATE | No |  |  |
| `expct_pyout_dt` | Expected Payout Date | Value before the change. Date a redemption should reach the bank account. Empty for other orders. | DATE | No |  |  |
| `otp_chlng_id` | OTP Challenge Identifier | Value before the change. Code that confirmed the order. One code confirms one order. | BIGINT | No |  |  |
| `rqst_hash` | Request Hash | Value before the change. Hash of the order's contents, so a repeated request with different contents is refused. | VARCHAR(64) | No |  |  |

### ord_line

One scheme within an order. Each line is sent to the exchange platform separately and has its own result. New in V8.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ord_line_id` | Order Line Identifier | Unique number that identifies this order line row, assigned by the database. | BIGINT | Yes | PK |  |
| `ord_id` | Order Identifier | Order this line belongs to. | BIGINT | Yes | FK to ord |  |
| `schm_id` | Scheme Identifier | Scheme to buy or redeem. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `folio_id` | Folio Identifier | Existing folio to use (an additional purchase or a redemption). Empty for a first purchase that will create a new folio. | BIGINT | No | FK to folio |  |
| `ord_line_amt` | Order Line Amount | Amount to invest or redeem in this scheme, in rupees. Empty if the redemption is by units. | NUMERIC(18,2) | No |  |  |
| `unt_qty` | Unit Quantity | Number of units to redeem. Empty for purchases, which are always by amount, and for redemptions by amount. | NUMERIC(18,4) | No |  |  |
| `rdm_all_ind` | Redeem All Indicator | True if the investor asked to redeem every unit in the folio. The amount and units are then not sent to the exchange. | BOOLEAN | Yes |  |  |
| `exch_ord_id` | Exchange Order Identifier | Order number given by the exchange platform, such as BSE StAR MF, when it accepts the line. | VARCHAR(100) | No |  |  |
| `sts_cd` | Status Code | Progress of this line: pending, submitted to the exchange, allotted by the fund house, rejected or failed. | VARCHAR(20) | Yes |  | PENDING, SUBMITTED, ALLOTTED, REJECTED, FAILED |
| `rej_rsn_txt` | Rejection Reason Text | Reason given by the exchange or the registrar for a rejected or failed line. Empty if it was not. | VARCHAR(500) | No |  |  |
| `allot_unt_qty` | Allotment Unit Quantity | Number of units the fund house allotted for a purchase, or sold for a redemption. | NUMERIC(18,4) | No |  |  |
| `allot_nav_amt` | Allotment NAV Amount | NAV applied to this line by the fund house, in rupees. | NUMERIC(18,6) | No |  |  |
| `allot_dt` | Allotment Date | Date the fund house allotted or redeemed the units. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `ord_line_ref_num` | Order Line Reference Number | Our own order number for this line, sent to the exchange platform. | VARCHAR(64) | No | Unique |  |
| `auth_url_txt` | Authorisation URL Text | Page where the investor approves the order. Empty if none is needed. | VARCHAR(512) | No |  |  |
| `apprv_sts_cd` | Approval Status Code | Whether the investor has approved this line. | VARCHAR(20) | No |  | PENDING_APPROVAL, APPROVED, REJECTED, EXPIRED |
| `apprv_ts` | Approval Timestamp | When the investor approved it. Empty until then. | TIMESTAMPTZ | No |  |  |
| `apprv_chnl_cd` | Approval Channel Code | How the investor approved it. | VARCHAR(20) | No |  | WHATSAPP_OTP, SMS_OTP, APP_BIOMETRIC |
| `suit_sts_cd` | Suitability Status Code | Whether the scheme suits the investor's risk profile. | VARCHAR(30) | No |  | PASSED, OVERRIDDEN_WITH_CONSENT, BLOCKED, NOT_ASSESSED |
| `allot_amt` | Allotment Amount | Amount the units were allotted for, in rupees. Empty until allotment. | NUMERIC(18,2) | No |  |  |

### ord_line_hist

Earlier versions of ord_line rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ord_line_hist_id` | Order Line History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `ord_line_id` | Order Line Identifier | Row of the main table (ord_line) that this old version belongs to. | BIGINT | Yes |  |  |
| `ord_id` | Order Identifier | Value before the change. Order this line belongs to. | BIGINT | Yes |  |  |
| `schm_id` | Scheme Identifier | Value before the change. Scheme to buy or redeem. | BIGINT | Yes |  |  |
| `folio_id` | Folio Identifier | Value before the change. Existing folio to use (an additional purchase or a redemption). Empty for a first purchase that will create a new folio. | BIGINT | No |  |  |
| `ord_line_amt` | Order Line Amount | Value before the change. Amount to invest or redeem in this scheme, in rupees. Empty if the redemption is by units. | NUMERIC(18,2) | No |  |  |
| `unt_qty` | Unit Quantity | Value before the change. Number of units to redeem. Empty for purchases, which are always by amount, and for redemptions by amount. | NUMERIC(18,4) | No |  |  |
| `rdm_all_ind` | Redeem All Indicator | Value before the change. True if the investor asked to redeem every unit in the folio. The amount and units are then not sent to the exchange. | BOOLEAN | Yes |  |  |
| `exch_ord_id` | Exchange Order Identifier | Value before the change. Order number given by the exchange platform, such as BSE StAR MF, when it accepts the line. | VARCHAR(100) | No |  |  |
| `sts_cd` | Status Code | Value before the change. Progress of this line: pending, submitted to the exchange, allotted by the fund house, rejected or failed. | VARCHAR(20) | Yes |  |  |
| `rej_rsn_txt` | Rejection Reason Text | Value before the change. Reason given by the exchange or the registrar for a rejected or failed line. Empty if it was not. | VARCHAR(500) | No |  |  |
| `allot_unt_qty` | Allotment Unit Quantity | Value before the change. Number of units the fund house allotted for a purchase, or sold for a redemption. | NUMERIC(18,4) | No |  |  |
| `allot_nav_amt` | Allotment NAV Amount | Value before the change. NAV applied to this line by the fund house, in rupees. | NUMERIC(18,6) | No |  |  |
| `allot_dt` | Allotment Date | Value before the change. Date the fund house allotted or redeemed the units. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `ord_line_ref_num` | Order Line Reference Number | Value before the change. Our own order number for this line, sent to the exchange platform. | VARCHAR(64) | No |  |  |
| `auth_url_txt` | Authorisation URL Text | Value before the change. Page where the investor approves the order. Empty if none is needed. | VARCHAR(512) | No |  |  |
| `apprv_sts_cd` | Approval Status Code | Value before the change. Whether the investor has approved this line. | VARCHAR(20) | No |  |  |
| `apprv_ts` | Approval Timestamp | Value before the change. When the investor approved it. Empty until then. | TIMESTAMPTZ | No |  |  |
| `apprv_chnl_cd` | Approval Channel Code | Value before the change. How the investor approved it. | VARCHAR(20) | No |  |  |
| `suit_sts_cd` | Suitability Status Code | Value before the change. Whether the scheme suits the investor's risk profile. | VARCHAR(30) | No |  |  |
| `allot_amt` | Allotment Amount | Value before the change. Amount the units were allotted for, in rupees. Empty until allotment. | NUMERIC(18,2) | No |  |  |

### otp_chlng

One-time codes sent to confirm a registration, a sign-in, a password reset or an order. Only a hash of the code is kept. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `otp_chlng_id` | OTP Challenge Identifier | Unique number that identifies this OTP Challenge row, assigned by the database. | BIGINT | Yes | PK |  |
| `pub_id` | Public Identifier | Random identifier sent to the app to name this code, so the row number is never shown. | VARCHAR(36) | Yes | Unique |  |
| `prps_cd` | Purpose Code | What the code confirms: a registration, a sign-in, a password reset or an order. | VARCHAR(20) | Yes |  | REGISTRATION, LOGIN, PASSWORD_RESET, ORDER |
| `usr_id` | User Identifier | User the code was sent to. Empty for a registration, and for a reset asked for an unknown account. | BIGINT | No | FK to usr |  |
| `otp_hash` | OTP Hash | Keyed one-way hash of the code. The code itself is never stored. | VARCHAR(64) | Yes |  |  |
| `msk_dest_txt` | Masked Destination Text | Mobile number the code went to, with all but the last 4 digits hidden. | VARCHAR(32) | Yes |  |  |
| `pyld_encr_txt` | Payload Encrypted Text | Registration details, encrypted, held until the mobile number is confirmed. Empty for other purposes. | TEXT | No |  |  |
| `cntxt_hash` | Context Hash | Hash of the exact order this code confirms, so it cannot be used for a changed order. Empty when it is not for an order. | VARCHAR(64) | No |  |  |
| `attmpt_cnt` | Attempt Count | Number of times a code has been entered for this row. | INTEGER | Yes |  |  |
| `expr_ts` | Expires Timestamp | When the code stops working. | TIMESTAMPTZ | Yes |  |  |
| `cnsm_ts` | Consumed Timestamp | When the code was used. Empty until then. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### prtnr_prfl

Mutual fund distributors (MFDs) registered with AMFI, through whom investors buy regular plans. The app calls them advisors. New in V5.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `prtnr_prfl_id` | Partner Profile Identifier | Unique number that identifies this partner profile row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | Login account of the distributor. Empty if the distributor has none. | BIGINT | No | FK to usr, Unique |  |
| `dspl_nm` | Display Name | Distributor's name as shown to investors. | VARCHAR(200) | Yes |  |  |
| `arn_num` | ARN Number | AMFI Registration Number (ARN), needed to sell mutual funds and earn commission. Links each order to the distributor. Unique. | VARCHAR(20) | Yes | Unique |  |
| `arn_expr_dt` | ARN Expires Date | Date the ARN expires. It must be renewed with AMFI to keep selling. | DATE | No |  |  |
| `euin_num` | EUIN Number | Default Employee Unique Identification Number (EUIN) for this distributor: AMFI's number for the salesperson who deals with investors. The one actually used is saved on each order. | VARCHAR(20) | No |  |  |
| `phn_num` | Phone Number | Phone number investors can use to reach the distributor. | VARCHAR(16) | No |  |  |
| `sts_cd` | Status Code | Whether the distributor is active, suspended or inactive on this platform. It is not the ARN's status with AMFI. | VARCHAR(20) | Yes |  | ACTIVE, SUSPENDED, INACTIVE |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `prtnr_cd` | Partner Code | Our own short code for the distributor. | VARCHAR(32) | No | Unique |  |
| `nism_num` | NISM Number | Number of the distributor's NISM certificate. | VARCHAR(64) | No |  |  |
| `nism_expr_dt` | NISM Expires Date | Date the NISM certificate expires. | DATE | No |  |  |
| `mdl_typ_cd` | Model Type Code | Business model agreed with the distributor. | VARCHAR(20) | No |  | MODEL_A, MODEL_B |
| `rvnu_shr_pct` | Revenue Share Percent | Distributor's share of the commission. | NUMERIC(8,5) | No |  |  |
| `mo_pltfm_fee_amt` | Month Platform Fee Amount | Platform fee the distributor pays each month, in rupees. | NUMERIC(18,2) | No |  |  |
| `fndng_prtnr_ind` | Founding Partner Indicator | True if the distributor is one of the founding partners. | BOOLEAN | Yes |  |  |
| `cmplnc_apprv_ts` | Compliance Approval Timestamp | When compliance approved the distributor. Empty until then. | TIMESTAMPTZ | No |  |  |

### prtnr_prfl_hist

Earlier versions of prtnr_prfl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `prtnr_prfl_hist_id` | Partner Profile History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `prtnr_prfl_id` | Partner Profile Identifier | Row of the main table (prtnr_prfl) that this old version belongs to. | BIGINT | Yes |  |  |
| `usr_id` | User Identifier | Value before the change. Login account of the distributor. Empty if the distributor has none. | BIGINT | No |  |  |
| `dspl_nm` | Display Name | Value before the change. Distributor's name as shown to investors. | VARCHAR(200) | Yes |  |  |
| `arn_num` | ARN Number | Value before the change. AMFI Registration Number (ARN), needed to sell mutual funds and earn commission. Links each order to the distributor. Unique. | VARCHAR(20) | Yes |  |  |
| `arn_expr_dt` | ARN Expires Date | Value before the change. Date the ARN expires. It must be renewed with AMFI to keep selling. | DATE | No |  |  |
| `euin_num` | EUIN Number | Value before the change. Default Employee Unique Identification Number (EUIN) for this distributor: AMFI's number for the salesperson who deals with investors. The one actually used is saved on each order. | VARCHAR(20) | No |  |  |
| `phn_num` | Phone Number | Value before the change. Phone number investors can use to reach the distributor. | VARCHAR(16) | No |  |  |
| `sts_cd` | Status Code | Value before the change. Whether the distributor is active, suspended or inactive on this platform. It is not the ARN's status with AMFI. | VARCHAR(20) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `prtnr_cd` | Partner Code | Value before the change. Our own short code for the distributor. | VARCHAR(32) | No |  |  |
| `nism_num` | NISM Number | Value before the change. Number of the distributor's NISM certificate. | VARCHAR(64) | No |  |  |
| `nism_expr_dt` | NISM Expires Date | Value before the change. Date the NISM certificate expires. | DATE | No |  |  |
| `mdl_typ_cd` | Model Type Code | Value before the change. Business model agreed with the distributor. | VARCHAR(20) | No |  |  |
| `rvnu_shr_pct` | Revenue Share Percent | Value before the change. Distributor's share of the commission. | NUMERIC(8,5) | No |  |  |
| `mo_pltfm_fee_amt` | Month Platform Fee Amount | Value before the change. Platform fee the distributor pays each month, in rupees. | NUMERIC(18,2) | No |  |  |
| `fndng_prtnr_ind` | Founding Partner Indicator | Value before the change. True if the distributor is one of the founding partners. | BOOLEAN | No |  |  |
| `cmplnc_apprv_ts` | Compliance Approval Timestamp | Value before the change. When compliance approved the distributor. Empty until then. | TIMESTAMPTZ | No |  |  |

### prtnr_pyout_stmt

Monthly statement of what a distributor is paid: their share of the commission, less fees and taxes. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `prtnr_pyout_stmt_id` | Partner Payout Statement Identifier | Unique number that identifies this partner payout statement row, assigned by the database. | BIGINT | Yes | PK |  |
| `prtnr_id` | Partner Identifier | Distributor who is paid. | BIGINT | Yes | FK to prtnr_prfl |  |
| `prd_mo_cd` | Period Month Code | Month the statement covers, written as YYYY-MM. | VARCHAR(7) | Yes |  |  |
| `gross_comm_amt` | Gross Commission Amount | Commission received for the distributor's investors in the month, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `prtnr_shr_pct` | Partner Share Percent | Distributor's share of that commission. | NUMERIC(8,5) | Yes |  |  |
| `calc_pyout_amt` | Calculated Payout Amount | Distributor's share in rupees, before deductions. | NUMERIC(18,2) | Yes |  |  |
| `pltfm_fee_amt` | Platform Fee Amount | Platform fee taken off. | NUMERIC(18,2) | No |  |  |
| `tds_amt` | TDS Amount | Income tax deducted at source (TDS). | NUMERIC(18,2) | Yes |  |  |
| `gst_amt` | GST Amount | Goods and services tax (GST). | NUMERIC(18,2) | No |  |  |
| `clwbk_adj_amt` | Clawback Adjustment Amount | Commission taken back by fund houses, for example after an early redemption. | NUMERIC(18,2) | No |  |  |
| `net_disb_amt` | Net Disbursed Amount | Amount paid to the distributor after all deductions. | NUMERIC(18,2) | Yes |  |  |
| `disb_bnk_ref_num` | Disbursed Bank Reference Number | Bank's reference for the payment. Empty until it is paid. | VARCHAR(64) | No |  |  |
| `sts_cd` | Status Code | Progress of the statement: calculated, disputed, checked or paid. | VARCHAR(20) | Yes |  | CALCULATED, DISPUTED, CHECKED, DISBURSED |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### prvdr_evnt

Notifications received from outside providers, such as KYC, payment and mandate updates, kept as received and processed once. New in V7.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `prvdr_evnt_id` | Provider Event Identifier | Unique number that identifies this provider event row, assigned by the database. | BIGINT | Yes | PK |  |
| `prvdr_cd` | Provider Code | Outside provider that sent the event, such as a KYC or payment provider. | VARCHAR(50) | Yes | Unique (combined) |  |
| `extl_evnt_id` | External Event Identifier | Provider's own identifier for the event. Stops a repeated event from being processed twice. | VARCHAR(200) | Yes | Unique (combined) |  |
| `evnt_typ_cd` | Event Type Code | Kind of event, as named by the provider. | VARCHAR(100) | Yes |  |  |
| `pyld_json` | Payload JSON | Full content of the event, as received. | JSONB | Yes |  |  |
| `sign_vld_ind` | Signature Valid Indicator | True if the event's digital signature proved that it came from the provider. | BOOLEAN | Yes |  |  |
| `proc_ts` | Processed Timestamp | When the event was processed. Empty while it is waiting. | TIMESTAMPTZ | No |  |  |
| `err_txt` | Error Text | Error met while processing the event. Empty if there was none. | TEXT | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `pyld_encr_txt` | Payload Encrypted Text | Full message from the provider, encrypted because it may contain personal details. pyld_json is then left as {}. | TEXT | No |  |  |

### ptfl_snpsht

Cost and market value of each holding at the end of each day, used for portfolio charts. New in V9.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `ptfl_snpsht_id` | Portfolio Snapshot Identifier | Unique number that identifies this portfolio snapshot row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor who owns the holding. | BIGINT | Yes | FK to ivstr_prfl |  |
| `hldg_id` | Holding Identifier | Holding that was valued. | BIGINT | Yes | FK to hldg, Unique (combined) |  |
| `snpsht_dt` | Snapshot Date | Date of the valuation. | DATE | Yes | Unique (combined) |  |
| `invst_amt` | Invested Amount | Cost of the units held on that date, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `mkt_val_amt` | Market Value Amount | Market value on that date, in rupees: units held multiplied by the NAV. | NUMERIC(18,2) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### pymt

Money collected from an investor for an order or a SIP instalment. Redemption payouts are not recorded here. New in V8.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `pymt_id` | Payment Identifier | Unique number that identifies this payment row, assigned by the database. | BIGINT | Yes | PK |  |
| `ord_id` | Order Identifier | Order being paid for. Empty if the payment is for a SIP instalment. | BIGINT | No | FK to ord |  |
| `sip_instl_id` | SIP Instalment Identifier | SIP instalment being paid for. Empty if the payment is for an order. | BIGINT | No | FK to sip_instl |  |
| `bnk_acct_id` | Bank Account Identifier | Bank account the money came from. | BIGINT | No | FK to bnk_acct |  |
| `mndt_id` | Mandate Identifier | Mandate used to collect the payment. Empty if none was used. | BIGINT | No | FK to mndt |  |
| `prvdr_ref_num` | Provider Reference Number | Payment provider's or bank's reference for the payment, used for reconciliation. | VARCHAR(200) | No |  |  |
| `pymt_mthd_cd` | Payment Method Code | How the money was collected: UPI or net banking for one-time payments, UPI AutoPay or eNACH for SIP instalments. | VARCHAR(20) | Yes |  | UPI, NET_BANKING, UPI_AUTOPAY, ENACH |
| `pymt_amt` | Payment Amount | Amount of the payment, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `sts_cd` | Status Code | State of the payment: pending, processing, successful, failed or refunded. | VARCHAR(20) | Yes |  | PENDING, PROCESSING, SUCCESSFUL, FAILED, REFUNDED |
| `paid_ts` | Paid Timestamp | When the payment succeeded. Empty until then. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `ref_num` | Reference Number | Our own reference for the payment. | VARCHAR(64) | No | Unique |  |
| `ivstr_id` | Investor Identifier | Investor who pays. | BIGINT | No | FK to ivstr_prfl |  |
| `pymt_url_txt` | Payment URL Text | Page where the investor pays. Empty if none is needed. | VARCHAR(1024) | No |  |  |
| `fail_rsn_txt` | Failure Reason Text | Why the payment failed. Empty if it did not. | VARCHAR(500) | No |  |  |

### pymt_hist

Earlier versions of pymt rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `pymt_hist_id` | Payment History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `pymt_id` | Payment Identifier | Row of the main table (pymt) that this old version belongs to. | BIGINT | Yes |  |  |
| `ord_id` | Order Identifier | Value before the change. Order being paid for. Empty if the payment is for a SIP instalment. | BIGINT | No |  |  |
| `sip_instl_id` | SIP Instalment Identifier | Value before the change. SIP instalment being paid for. Empty if the payment is for an order. | BIGINT | No |  |  |
| `bnk_acct_id` | Bank Account Identifier | Value before the change. Bank account the money came from. | BIGINT | No |  |  |
| `mndt_id` | Mandate Identifier | Value before the change. Mandate used to collect the payment. Empty if none was used. | BIGINT | No |  |  |
| `prvdr_ref_num` | Provider Reference Number | Value before the change. Payment provider's or bank's reference for the payment, used for reconciliation. | VARCHAR(200) | No |  |  |
| `pymt_mthd_cd` | Payment Method Code | Value before the change. How the money was collected: UPI or net banking for one-time payments, UPI AutoPay or eNACH for SIP instalments. | VARCHAR(20) | Yes |  |  |
| `pymt_amt` | Payment Amount | Value before the change. Amount of the payment, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `sts_cd` | Status Code | Value before the change. State of the payment: pending, processing, successful, failed or refunded. | VARCHAR(20) | Yes |  |  |
| `paid_ts` | Paid Timestamp | Value before the change. When the payment succeeded. Empty until then. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `ref_num` | Reference Number | Value before the change. Our own reference for the payment. | VARCHAR(64) | No |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who pays. | BIGINT | No |  |  |
| `pymt_url_txt` | Payment URL Text | Value before the change. Page where the investor pays. Empty if none is needed. | VARCHAR(1024) | No |  |  |
| `fail_rsn_txt` | Failure Reason Text | Value before the change. Why the payment failed. Empty if it did not. | VARCHAR(500) | No |  |  |

### rfrsh_tkn

Tokens that keep a user signed in without asking for the password again. Each one is used once and then replaced. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `rfrsh_tkn_id` | Refresh Token Identifier | Unique number that identifies this refresh token row, assigned by the database. | BIGINT | Yes | PK |  |
| `sess_id` | Session Identifier | Signed-in session this token belongs to. | BIGINT | Yes | FK to usr_sess |  |
| `tkn_hash` | Token Hash | One-way hash of the refresh token. The token itself is never stored. | VARCHAR(128) | Yes | Unique |  |
| `rplc_tkn_id` | Replacement Token Identifier | Newer token that replaced this one. Empty if it has not been replaced. | BIGINT | No | FK to rfrsh_tkn |  |
| `expr_ts` | Expires Timestamp | When the token stops being valid. | TIMESTAMPTZ | Yes |  |  |
| `used_ts` | Used Timestamp | When the token was exchanged for a new one. Empty if unused. | TIMESTAMPTZ | No |  |  |
| `rvk_ts` | Revoked Timestamp | When the token was cancelled before it expired. Empty if it was not. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_ans_optn

Answers an investor can choose for each risk question, with the points each one gives. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_ans_optn_id` | Risk Answer Option Identifier | Unique number that identifies this risk answer option row, assigned by the database. | BIGINT | Yes | PK |  |
| `qstn_id` | Question Identifier | Question the answer belongs to. | BIGINT | Yes | FK to risk_qstn, Unique (combined) |  |
| `optn_num` | Option Number | Number of the answer within its question. | INTEGER | Yes | Unique (combined) |  |
| `pnt_cnt` | Point Count | Points the answer gives. | INTEGER | Yes |  |  |
| `en_txt` | English Text | Answer in English. | VARCHAR(255) | Yes |  |  |
| `hi_txt` | Hindi Text | Answer in Hindi. Empty means English is shown. | VARCHAR(255) | No |  |  |
| `mr_txt` | Marathi Text | Answer in Marathi. Empty means English is shown. | VARCHAR(255) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_asst_rtn

Yearly return assumed for each asset class when a goal proposal is worked out. It is an assumption, not a promise. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_asst_rtn_id` | Risk Asset Return Identifier | Unique number that identifies this risk asset return row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the questionnaire the assumption belongs to. | INTEGER | Yes | FK to risk_qstnr, Unique (combined) |  |
| `asst_cls_cd` | Asset Class Code | Asset class, such as equity, debt or gold. | VARCHAR(20) | Yes | Unique (combined) |  |
| `expct_rtn_pct` | Expected Return Percent | Assumed return in percent a year. | NUMERIC(8,5) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_mdl_ptfl

Which model portfolio is proposed for each risk tier and number of years to the goal. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_mdl_ptfl_id` | Risk Model Portfolio Identifier | Unique number that identifies this risk model portfolio row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the questionnaire the rule belongs to. | INTEGER | Yes | FK to risk_qstnr, Unique (combined) |  |
| `tier_cd` | Tier Code | Risk tier the rule is for. | VARCHAR(30) | Yes | Unique (combined) | CONSERVATIVE, MODERATE, MODERATELY_AGGRESSIVE, AGGRESSIVE |
| `from_yr_cnt` | From Year Count | Shortest number of years to the goal. | INTEGER | Yes | Unique (combined) |  |
| `to_yr_cnt` | To Year Count | Longest number of years to the goal. Empty means no upper limit. | INTEGER | No |  |  |
| `ptfl_cd` | Portfolio Code | Model portfolio that is proposed. | VARCHAR(20) | Yes |  | SHORT_TERM_GOAL, RETIREE, GROWTH_LITE, GROWTH |
| `wthout_cmpsr_ptfl_cd` | Without Composure Portfolio Code | Portfolio proposed instead if the investor did not pass the composure questions. Empty means the same one. | VARCHAR(20) | No |  | SHORT_TERM_GOAL, RETIREE, GROWTH_LITE, GROWTH |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_prfl

Result of each risk questionnaire an investor has answered. Every result is kept and the newest one counts. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_prfl_id` | Risk Profile Identifier | Unique number that identifies this risk profile row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor who answered. | BIGINT | Yes | FK to ivstr_prfl |  |
| `cpcty_scr` | Capacity Score | Points for the ability to take risk, such as age, savings and dependants. | INTEGER | Yes |  |  |
| `tlrnc_scr` | Tolerance Score | Points for the willingness to take risk. | INTEGER | Yes |  |  |
| `risk_scr` | Risk Score | Score used to choose the tier. | INTEGER | Yes |  |  |
| `tier_cd` | Tier Code | Risk tier the score gives. | VARCHAR(30) | Yes |  | CONSERVATIVE, MODERATE, MODERATELY_AGGRESSIVE, AGGRESSIVE |
| `resp_json` | Response JSON | Answer chosen for each question. | JSONB | Yes |  |  |
| `ver_num` | Version Number | Version of the questionnaire that was answered. | INTEGER | Yes | FK to risk_qstnr |  |
| `expr_ts` | Expires Timestamp | When the result stops being valid and the investor must answer again. | TIMESTAMPTZ | Yes |  |  |
| `cmpsr_scr` | Composure Score | Points for composure when markets fall. Empty for versions that do not ask about it. | INTEGER | No |  |  |
| `cmpsr_cd` | Composure Code | Whether the investor passed the composure questions. Empty for versions that do not ask them. | VARCHAR(20) | No |  | PASSED, NOT_PASSED, UNTESTED |
| `say_do_gap_ind` | Say Do Gap Indicator | True if what the investor says about risk does not match what they have done in the past. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_ptfl_line

Fund categories in each model portfolio and the share each one gets. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_ptfl_line_id` | Risk Portfolio Line Identifier | Unique number that identifies this risk portfolio line row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the questionnaire the portfolio belongs to. | INTEGER | Yes | FK to risk_qstnr, Unique (combined) |  |
| `ptfl_cd` | Portfolio Code | Model portfolio the line belongs to. | VARCHAR(20) | Yes | Unique (combined) | SHORT_TERM_GOAL, RETIREE, GROWTH_LITE, GROWTH |
| `pos_num` | Position Number | Place of the line in the portfolio. | INTEGER | Yes | Unique (combined) |  |
| `ctgry_nm` | Category Name | Fund category, such as Flexi Cap. | VARCHAR(60) | Yes |  |  |
| `asst_cls_cd` | Asset Class Code | Asset class of the category. | VARCHAR(20) | Yes |  |  |
| `wght_pct` | Weight Percent | Share of the money that goes into the category. The lines of a portfolio add up to 100. | NUMERIC(8,5) | Yes |  |  |
| `high_risk_ind` | High Risk Indicator | True if funds of this category carry a Very High riskometer. | BOOLEAN | Yes |  |  |
| `mid_sml_ind` | Mid Small Indicator | True for mid cap and small cap categories. | BOOLEAN | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_qstn

Questions of each version of the risk questionnaire. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_qstn_id` | Risk Question Identifier | Unique number that identifies this risk question row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the questionnaire the question belongs to. | INTEGER | Yes | FK to risk_qstnr, Unique (combined) |  |
| `qstn_cd` | Question Code | Short name of the question, such as age. Answers are stored under it. | VARCHAR(32) | Yes | Unique (combined) |  |
| `sect_cd` | Section Code | What the question measures: ability to take risk, willingness to take it, or composure when markets fall. | VARCHAR(20) | Yes |  | CAPACITY, TOLERANCE, COMPOSURE |
| `pos_num` | Position Number | Place of the question in the list. | INTEGER | Yes |  |  |
| `en_txt` | English Text | Question in English. | VARCHAR(500) | Yes |  |  |
| `hi_txt` | Hindi Text | Question in Hindi. Empty means English is shown. | VARCHAR(500) | No |  |  |
| `mr_txt` | Marathi Text | Question in Marathi. Empty means English is shown. | VARCHAR(500) | No |  |  |
| `pass_min_pnt_cnt` | Passed Minimum Point Count | Points an answer needs to pass, for composure questions. Empty for the others. | INTEGER | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_qstnr

Versions of the risk questionnaire. The questions, scoring and portfolios of a version that has been used are never changed; a change is a new version. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_qstnr_id` | Risk Questionnaire Identifier | Unique number that identifies this risk questionnaire row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version number, which the other risk tables refer to. | INTEGER | Yes | Unique |  |
| `sts_cd` | Status Code | Whether the version is a draft, the one in use, or retired. | VARCHAR(20) | Yes |  | DRAFT, ACTIVE, RETIRED |
| `vld_mo_cnt` | Valid Month Count | How many months an investor's result stays valid. | INTEGER | Yes |  |  |
| `note_txt` | Note Text | What changed in this version. | VARCHAR(255) | No |  |  |
| `apprv_by_nm` | Approval By Name | Name of the person who approved it. Empty until it is approved. | VARCHAR(255) | No |  |  |
| `actv_ts` | Active Timestamp | When the version came into use. Empty until then. | TIMESTAMPTZ | No |  |  |
| `rtn_rng_pct` | Return Range Percent | How far above and below the expected return a goal proposal shows. Empty if no range is shown. | NUMERIC(8,5) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_rskmtr_lmt

Most that an investor in each risk tier may hold in very high risk funds and in mid and small cap funds. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_rskmtr_lmt_id` | Risk Riskometer Limit Identifier | Unique number that identifies this risk riskometer limit row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the questionnaire the limit belongs to. | INTEGER | Yes | FK to risk_qstnr, Unique (combined) |  |
| `tier_cd` | Tier Code | Risk tier the limit is for. | VARCHAR(30) | Yes | Unique (combined) | CONSERVATIVE, MODERATE, MODERATELY_AGGRESSIVE, AGGRESSIVE |
| `cmpsr_pass_ind` | Composure Passed Indicator | True for investors who passed the composure questions. | BOOLEAN | Yes | Unique (combined) |  |
| `high_risk_pct` | High Risk Percent | Highest share allowed in funds with a Very High riskometer. | NUMERIC(8,5) | Yes |  |  |
| `mid_sml_pct` | Mid Small Percent | Highest share allowed in mid cap and small cap funds. | NUMERIC(8,5) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### risk_tier_band

Range of scores that puts an investor in each risk tier. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `risk_tier_band_id` | Risk Tier Band Identifier | Unique number that identifies this risk tier band row, assigned by the database. | BIGINT | Yes | PK |  |
| `ver_num` | Version Number | Version of the questionnaire the range belongs to. | INTEGER | Yes | FK to risk_qstnr, Unique (combined) |  |
| `tier_cd` | Tier Code | Risk tier: conservative, moderate, moderately aggressive or aggressive. | VARCHAR(30) | Yes | Unique (combined) | CONSERVATIVE, MODERATE, MODERATELY_AGGRESSIVE, AGGRESSIVE |
| `min_scr` | Minimum Score | Lowest score in the tier. | INTEGER | Yes |  |  |
| `max_scr` | Maximum Score | Highest score in the tier. | INTEGER | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### rpt_file

Reports prepared for an investor, such as the capital gains statement for tax filing and the account statement. New in V9.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `rpt_file_id` | Report File Identifier | Unique number that identifies this report file row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor the report is for. | BIGINT | Yes | FK to ivstr_prfl |  |
| `rpt_typ_cd` | Report Type Code | CAPITAL_GAINS lists profit and loss on redeemed units for tax filing. STATEMENT lists transactions and holdings. | VARCHAR(30) | Yes |  | CAPITAL_GAINS, STATEMENT |
| `fin_yr_cd` | Financial Year Code | Indian financial year the report covers (April to March), such as 2026-27. | VARCHAR(7) | Yes |  |  |
| `strg_key_txt` | Storage Key Text | Location of the file in storage. Empty until the report is ready. | VARCHAR(500) | No |  |  |
| `sts_cd` | Status Code | State of the report: pending, ready, failed or expired. | VARCHAR(20) | Yes |  | PENDING, READY, FAILED, EXPIRED |
| `expr_ts` | Expires Timestamp | When the report file can no longer be downloaded. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### rt_lmt

Counts of recent requests, shared by all copies of the API, used to slow down repeated attempts such as guessing a code. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `rt_lmt_id` | Rate Limit Identifier | Unique number that identifies this rate limit row, assigned by the database. | BIGINT | Yes | PK |  |
| `bckt_txt` | Bucket Text | Which limit this counts, its time window and a hash of who is being counted. | VARCHAR(128) | Yes | Unique |  |
| `hit_cnt` | Hit Count | Number of requests counted in this window. | INTEGER | Yes |  |  |
| `expr_ts` | Expires Timestamp | When the window ends and the row can be removed. | TIMESTAMPTZ | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### schm_bmrk

Benchmark index that each scheme's performance is measured against. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_bmrk_id` | Scheme Benchmark Identifier | Unique number that identifies this scheme benchmark row, assigned by the database. | BIGINT | Yes | PK |  |
| `schm_id` | Scheme Identifier | Scheme that is compared with this benchmark. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `bmrk_nm` | Benchmark Name | Name of the benchmark index, such as NIFTY 50 TRI. TRI means that dividends are included. | VARCHAR(200) | Yes |  |  |
| `bmrk_cd` | Benchmark Code | Short code of the benchmark. Matches the code in the daily index values table. | VARCHAR(50) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### schm_comm_rt

Trail commission rate that the fund house pays the distributor for each scheme, over time. Applies to regular plans only. New in V5.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_comm_rt_id` | Scheme Commission Rate Identifier | Unique number that identifies this scheme commission rate row, assigned by the database. | BIGINT | Yes | PK |  |
| `schm_id` | Scheme Identifier | Scheme the commission rate applies to. | BIGINT | Yes | FK to mtl_fnd_schm, Unique (combined) |  |
| `trl_pct` | Trail Percent | Yearly trail commission rate, in percent. Worked out daily on the current market value of the units sold through the distributor, not on the amount first invested. | NUMERIC(8,5) | Yes |  |  |
| `eff_from_dt` | Effective From Date | First date the commission rate applies. | DATE | Yes | Unique (combined) |  |
| `eff_to_dt` | Effective To Date | Last date the commission rate applies. Empty means it is the current rate. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### schm_ctgry_mstr

SEBI scheme categories used to group and compare funds, such as Large Cap Fund or Liquid Fund. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_ctgry_mstr_id` | Scheme Category Master Identifier | Unique number that identifies this scheme category master row, assigned by the database. | BIGINT | Yes | PK |  |
| `ctgry_cd` | Category Code | Short code that identifies the fund category. Unique. | VARCHAR(80) | Yes | Unique |  |
| `ctgry_nm` | Category Name | Name of the scheme category, following SEBI's categorisation of mutual fund schemes, such as Large Cap Fund. | VARCHAR(200) | Yes |  |  |
| `asst_cls_cd` | Asset Class Code | Broad group of the category, such as equity, debt or hybrid. UNKNOWN until it is filled in. | VARCHAR(30) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### schm_doc

Official documents of each scheme, such as the scheme information document (SID), key information memorandum (KIM) and factsheet. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_doc_id` | Scheme Document Identifier | Unique number that identifies this scheme document row, assigned by the database. | BIGINT | Yes | PK |  |
| `schm_id` | Scheme Identifier | Scheme the document belongs to. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `doc_typ_cd` | Document Type Code | Kind of document, such as a scheme information document (SID), key information memorandum (KIM) or factsheet. | VARCHAR(40) | Yes |  |  |
| `ttl_txt` | Title Text | Title of the document, as shown to users. | VARCHAR(200) | Yes |  |  |
| `url_txt` | URL Text | Web address of the document. | VARCHAR(1000) | Yes |  |  |
| `publ_dt` | Published Date | Date the document was published. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### schm_nav_hist

Net asset value (NAV) of each scheme for every business day, as published by AMFI. Used to value holdings and draw charts. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_nav_hist_id` | Scheme NAV History Identifier | Unique number that identifies this scheme NAV history row, assigned by the database. | BIGINT | Yes | PK |  |
| `schm_id` | Scheme Identifier | Scheme the NAV belongs to. | BIGINT | Yes | FK to mtl_fnd_schm, Unique (combined) |  |
| `nav_dt` | NAV Date | Date the NAV applies to. | DATE | Yes | Unique (combined) |  |
| `nav_amt` | NAV Amount | Net asset value (NAV) of one unit on that date, in rupees. | NUMERIC(18,6) | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### schm_perf_snpsht

Past returns of each scheme over standard periods, calculated up to a given date. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_perf_snpsht_id` | Scheme Performance Snapshot Identifier | Unique number that identifies this scheme performance snapshot row, assigned by the database. | BIGINT | Yes | PK |  |
| `schm_id` | Scheme Identifier | Scheme the returns belong to. | BIGINT | Yes | FK to mtl_fnd_schm, Unique (combined) |  |
| `as_of_dt` | As Of Date | Date the returns were calculated up to. | DATE | Yes | Unique (combined) |  |
| `rtn_1_mo_pct` | Return 1 Month Percent | Scheme return over the last 1 month, in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_3_mo_pct` | Return 3 Month Percent | Scheme return over the last 3 months, in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_6_mo_pct` | Return 6 Month Percent | Scheme return over the last 6 months, in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_1_yr_pct` | Return 1 Year Percent | Scheme return over the last 1 year, in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_3_yr_pct` | Return 3 Year Percent | Scheme return per year over the last 3 years (compound annual growth rate), in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_5_yr_pct` | Return 5 Year Percent | Scheme return per year over the last 5 years (compound annual growth rate), in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_10_yr_pct` | Return 10 Year Percent | Scheme return per year over the last 10 years (compound annual growth rate), in percent. | NUMERIC(8,5) | No |  |  |
| `rtn_since_incpt_pct` | Return Since Inception Percent | Scheme return since launch, in percent. A yearly rate if the scheme is more than a year old. | NUMERIC(8,5) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `metr_json` | Metric JSON | Returns for each period with how and from which dates each was worked out, as the app shows them. | JSONB | No |  |  |

### schm_rcmnd

Schemes the firm or a distributor chooses to feature in the app, with a note for investors. New in V5.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `schm_rcmnd_id` | Scheme Recommendation Identifier | Unique number that identifies this scheme recommendation row, assigned by the database. | BIGINT | Yes | PK |  |
| `schm_id` | Scheme Identifier | Scheme being featured. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `prtnr_id` | Partner Identifier | Distributor featuring the scheme. Empty means it applies to the whole firm. | BIGINT | No | FK to prtnr_prfl |  |
| `note_txt` | Note Text | Note about the scheme, shown to investors. | TEXT | No |  |  |
| `core_pick_ind` | Core Pick Indicator | True if the scheme is one of the firm's main picks. | BOOLEAN | Yes |  |  |
| `sort_seq_num` | Sort Sequence Number | Position in the list. Lower numbers are shown first. | INTEGER | Yes |  |  |
| `vld_from_dt` | Valid From Date | First date the recommendation is shown. | DATE | Yes |  |  |
| `vld_to_dt` | Valid To Date | Last date the recommendation is shown. Empty means no end date. | DATE | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### shlf_rvw

Quarterly reviews of funds. Approving one makes its chosen funds the only ones that may be recommended. New in V12.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `shlf_rvw_id` | Shelf Review Identifier | Unique number that identifies this shelf review row, assigned by the database. | BIGINT | Yes | PK |  |
| `src_nm` | Source Name | File the figures came from. | VARCHAR(255) | Yes |  |  |
| `sts_cd` | Status Code | Whether the review is a draft or approved. | VARCHAR(20) | Yes |  | DRAFT, APPROVED |
| `apprv_by_nm` | Approval By Name | Name of the person who approved it. Empty until it is approved. | VARCHAR(255) | No |  |  |
| `apprv_ts` | Approval Timestamp | When it was approved. Empty until then. | TIMESTAMPTZ | No |  |  |
| `vld_to_dt` | Valid To Date | Last day the approved list may be used. Empty until it is approved. | DATE | No |  |  |
| `rule_ver_num` | Rule Version Number | Version of the scoring rules that was used. Empty means version 1. | INTEGER | No | FK to fnd_scr_ver |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### sip_instl

Each due instalment of a SIP and whether it was collected and units were allotted. New in V8.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `sip_instl_id` | SIP Instalment Identifier | Unique number that identifies this SIP instalment row, assigned by the database. | BIGINT | Yes | PK |  |
| `sip_plan_id` | SIP Plan Identifier | SIP the instalment belongs to. | BIGINT | Yes | FK to sip_plan, Unique (combined) |  |
| `instl_num` | Instalment Number | Position of the instalment in the SIP, starting at 1. | INTEGER | Yes | Unique (combined) |  |
| `due_dt` | Due Date | Date the instalment is due. | DATE | Yes |  |  |
| `instl_amt` | Instalment Amount | Amount of the instalment, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `sts_cd` | Status Code | Progress of the instalment: due, submitted for debit, paid, units allotted, failed (for example, low bank balance) or skipped. | VARCHAR(20) | Yes |  | DUE, SUBMITTED, PAID, ALLOTTED, FAILED, SKIPPED |
| `fail_rsn_txt` | Failure Reason Text | Why the instalment failed. Empty if it did not. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `instl_ref_num` | Instalment Reference Number | Our own order number for the instalment, sent to the exchange platform. | VARCHAR(64) | No | Unique |  |
| `exch_ref_num` | Exchange Reference Number | Exchange platform's number for the instalment. Empty until it accepts it. | VARCHAR(64) | No |  |  |

### sip_instl_hist

Earlier versions of sip_instl rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `sip_instl_hist_id` | SIP Instalment History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `sip_instl_id` | SIP Instalment Identifier | Row of the main table (sip_instl) that this old version belongs to. | BIGINT | Yes |  |  |
| `sip_plan_id` | SIP Plan Identifier | Value before the change. SIP the instalment belongs to. | BIGINT | Yes |  |  |
| `instl_num` | Instalment Number | Value before the change. Position of the instalment in the SIP, starting at 1. | INTEGER | Yes |  |  |
| `due_dt` | Due Date | Value before the change. Date the instalment is due. | DATE | Yes |  |  |
| `instl_amt` | Instalment Amount | Value before the change. Amount of the instalment, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `sts_cd` | Status Code | Value before the change. Progress of the instalment: due, submitted for debit, paid, units allotted, failed (for example, low bank balance) or skipped. | VARCHAR(20) | Yes |  |  |
| `fail_rsn_txt` | Failure Reason Text | Value before the change. Why the instalment failed. Empty if it did not. | VARCHAR(500) | No |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `instl_ref_num` | Instalment Reference Number | Value before the change. Our own order number for the instalment, sent to the exchange platform. | VARCHAR(64) | No |  |  |
| `exch_ref_num` | Exchange Reference Number | Value before the change. Exchange platform's number for the instalment. Empty until it accepts it. | VARCHAR(64) | No |  |  |

### sip_plan

Systematic Investment Plans (SIPs): an instruction to invest a fixed amount in one scheme at regular intervals. New in V8.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `sip_plan_id` | SIP Plan Identifier | Unique number that identifies this SIP plan row, assigned by the database. | BIGINT | Yes | PK |  |
| `ord_line_id` | Order Line Identifier | Order line that started this SIP. | BIGINT | Yes | FK to ord_line, Unique |  |
| `ivstr_id` | Investor Identifier | Investor who owns the SIP. | BIGINT | Yes | FK to ivstr_prfl |  |
| `schm_id` | Scheme Identifier | Scheme the SIP invests in. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `folio_id` | Folio Identifier | Folio the units are added to. Empty until the folio is known. | BIGINT | No | FK to folio |  |
| `goal_id` | Goal Identifier | Goal the SIP is for. Empty if it is not linked to a goal. | BIGINT | No | FK to goal |  |
| `mndt_id` | Mandate Identifier | Bank mandate used to collect the instalments automatically. | BIGINT | Yes | FK to mndt |  |
| `sip_amt` | SIP Amount | Amount of each instalment, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `sip_dy_num` | SIP Day Number | Day of the month each instalment is due, from 1 to 28, so that it exists in every month. | SMALLINT | Yes |  |  |
| `step_up_pct` | Step Up Percent | Percentage by which the instalment rises at each step-up (also called SIP top-up). Empty if it does not rise. | NUMERIC(8,5) | No |  |  |
| `step_up_freq_cd` | Step Up Frequency Code | How often the instalment rises: quarterly, half-yearly or yearly. Empty if it does not rise. | VARCHAR(20) | No |  | QUARTERLY, HALF_YEARLY, YEARLY |
| `strt_dt` | Start Date | Date the SIP starts. | DATE | Yes |  |  |
| `end_dt` | End Date | Date the SIP ends. Empty if it runs until stopped. | DATE | No |  |  |
| `nxt_instl_dt` | Next Instalment Date | Date of the next instalment. | DATE | No |  |  |
| `paus_untl_dt` | Paused Until Date | Date until which instalments are paused without cancelling the SIP. Empty if it is not paused. | DATE | No |  |  |
| `sts_cd` | Status Code | State of the SIP: pending registration, active, paused, stopped by the investor or completed. | VARCHAR(20) | Yes |  | PENDING, ACTIVE, PAUSED, STOPPED, COMPLETED |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `plan_typ_cd` | Plan Type Code | Kind of plan: SIP (invest regularly), STP (move between schemes) or SWP (withdraw regularly). | VARCHAR(10) | Yes |  | SIP, STP, SWP |
| `prtnr_id` | Partner Identifier | Distributor who gets the commission for this plan. Empty if there is none. | BIGINT | No | FK to prtnr_prfl |  |
| `tgt_schm_id` | Target Scheme Identifier | Scheme the money moves to, for an STP. Empty for other plans. | BIGINT | No | FK to mtl_fnd_schm |  |
| `freq_cd` | Frequency Code | How often an instalment falls due. | VARCHAR(20) | Yes |  | MONTHLY, QUARTERLY |
| `stop_ts` | Stopped Timestamp | When the investor stopped the plan. Empty if it is not stopped. | TIMESTAMPTZ | No |  |  |
| `stop_rsn_txt` | Stopped Reason Text | Reason the investor gave for stopping. | VARCHAR(255) | No |  |  |

### sip_plan_hist

Earlier versions of sip_plan rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `sip_plan_hist_id` | SIP Plan History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `sip_plan_id` | SIP Plan Identifier | Row of the main table (sip_plan) that this old version belongs to. | BIGINT | Yes |  |  |
| `ord_line_id` | Order Line Identifier | Value before the change. Order line that started this SIP. | BIGINT | Yes |  |  |
| `ivstr_id` | Investor Identifier | Value before the change. Investor who owns the SIP. | BIGINT | Yes |  |  |
| `schm_id` | Scheme Identifier | Value before the change. Scheme the SIP invests in. | BIGINT | Yes |  |  |
| `folio_id` | Folio Identifier | Value before the change. Folio the units are added to. Empty until the folio is known. | BIGINT | No |  |  |
| `goal_id` | Goal Identifier | Value before the change. Goal the SIP is for. Empty if it is not linked to a goal. | BIGINT | No |  |  |
| `mndt_id` | Mandate Identifier | Value before the change. Bank mandate used to collect the instalments automatically. | BIGINT | Yes |  |  |
| `sip_amt` | SIP Amount | Value before the change. Amount of each instalment, in rupees. | NUMERIC(18,2) | Yes |  |  |
| `sip_dy_num` | SIP Day Number | Value before the change. Day of the month each instalment is due, from 1 to 28, so that it exists in every month. | SMALLINT | Yes |  |  |
| `step_up_pct` | Step Up Percent | Value before the change. Percentage by which the instalment rises at each step-up (also called SIP top-up). Empty if it does not rise. | NUMERIC(8,5) | No |  |  |
| `step_up_freq_cd` | Step Up Frequency Code | Value before the change. How often the instalment rises: quarterly, half-yearly or yearly. Empty if it does not rise. | VARCHAR(20) | No |  |  |
| `strt_dt` | Start Date | Value before the change. Date the SIP starts. | DATE | Yes |  |  |
| `end_dt` | End Date | Value before the change. Date the SIP ends. Empty if it runs until stopped. | DATE | No |  |  |
| `nxt_instl_dt` | Next Instalment Date | Value before the change. Date of the next instalment. | DATE | No |  |  |
| `paus_untl_dt` | Paused Until Date | Value before the change. Date until which instalments are paused without cancelling the SIP. Empty if it is not paused. | DATE | No |  |  |
| `sts_cd` | Status Code | Value before the change. State of the SIP: pending registration, active, paused, stopped by the investor or completed. | VARCHAR(20) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `plan_typ_cd` | Plan Type Code | Value before the change. Kind of plan: SIP (invest regularly), STP (move between schemes) or SWP (withdraw regularly). | VARCHAR(10) | No |  |  |
| `prtnr_id` | Partner Identifier | Value before the change. Distributor who gets the commission for this plan. Empty if there is none. | BIGINT | No |  |  |
| `tgt_schm_id` | Target Scheme Identifier | Value before the change. Scheme the money moves to, for an STP. Empty for other plans. | BIGINT | No |  |  |
| `freq_cd` | Frequency Code | Value before the change. How often an instalment falls due. | VARCHAR(20) | No |  |  |
| `stop_ts` | Stopped Timestamp | Value before the change. When the investor stopped the plan. Empty if it is not stopped. | TIMESTAMPTZ | No |  |  |
| `stop_rsn_txt` | Stopped Reason Text | Value before the change. Reason the investor gave for stopping. | VARCHAR(255) | No |  |  |

### supp_cnvrs

Support chats between a user and their distributor or the support team. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `supp_cnvrs_id` | Support Conversation Identifier | Unique number that identifies this support conversation row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User who started the conversation. | BIGINT | Yes | FK to usr |  |
| `prtnr_id` | Partner Identifier | Distributor handling the conversation. Empty if none is assigned. | BIGINT | No | FK to prtnr_prfl |  |
| `sts_cd` | Status Code | Whether the conversation is open or closed. | VARCHAR(20) | Yes |  | OPEN, CLOSED |
| `last_msg_ts` | Last Message Timestamp | When the latest message was sent. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### supp_msg

Individual messages in support chats and questions to the assistant. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `supp_msg_id` | Support Message Identifier | Unique number that identifies this support message row, assigned by the database. | BIGINT | Yes | PK |  |
| `cnvrs_id` | Conversation Identifier | Conversation the message belongs to. Empty for questions from people who are not signed in. | BIGINT | No | FK to supp_cnvrs |  |
| `sndr_typ_cd` | Sender Type Code | Who sent the message: the investor, the assistant, or the distributor's team (ADVISOR). | VARCHAR(20) | Yes |  | INVESTOR, ASSISTANT, ADVISOR |
| `body_txt` | Body Text | Text of the message. | TEXT | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `sndr_usr_id` | Sender User Identifier | User who wrote the message. Empty for the assistant and for signed-out visitors. | BIGINT | No | FK to usr |  |

### tgt_alloc

Mix of asset classes an investor aims to hold, such as 60% equity and 40% debt. New in V6.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `tgt_alloc_id` | Target Allocation Identifier | Unique number that identifies this target allocation row, assigned by the database. | BIGINT | Yes | PK |  |
| `ivstr_id` | Investor Identifier | Investor the target belongs to. | BIGINT | Yes | FK to ivstr_prfl, Unique (combined) |  |
| `asst_cls_cd` | Asset Class Code | Asset class the target is for, such as equity or debt. | VARCHAR(30) | Yes | Unique (combined) |  |
| `tgt_pct` | Target Percent | Share of the portfolio's market value that should be in this asset class, in percent. | NUMERIC(8,5) | Yes |  |  |
| `set_by_usr_id` | Set By User Identifier | User who set the target. Empty if the system set it. | BIGINT | No | FK to usr |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### txn

Transactions confirmed by the fund house's registrar. This is the official record that holdings are worked out from. New in V9.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `txn_id` | Transaction Identifier | Unique number that identifies this transaction row, assigned by the database. | BIGINT | Yes | PK |  |
| `folio_id` | Folio Identifier | Folio the transaction belongs to. | BIGINT | Yes | FK to folio |  |
| `schm_id` | Scheme Identifier | Scheme that was bought, redeemed or switched, or that paid IDCW. | BIGINT | Yes | FK to mtl_fnd_schm |  |
| `ord_line_id` | Order Line Identifier | Order line that led to the transaction. Empty if it was not placed here, for example when found in a registrar feed or statement. | BIGINT | No | FK to ord_line |  |
| `txn_typ_cd` | Transaction Type Code | PURCHASE, SIP and SWITCH_IN add units. REDEMPTION and SWITCH_OUT remove them. IDCW is a payout to the investor. | VARCHAR(20) | Yes |  | PURCHASE, SIP, REDEMPTION, SWITCH_IN, SWITCH_OUT, IDCW |
| `trd_dt` | Trade Date | Date whose NAV was applied to the transaction. | DATE | Yes |  |  |
| `txn_amt` | Transaction Amount | Value of the transaction, in rupees. A reversal by the registrar can be negative. | NUMERIC(18,2) | Yes |  |  |
| `unt_qty` | Unit Quantity | Number of units added or removed. 0 for an IDCW payout; a reversal can be negative. | NUMERIC(18,4) | Yes |  |  |
| `nav_amt` | NAV Amount | NAV applied to the transaction, in rupees for each unit. | NUMERIC(18,6) | No |  |  |
| `src_cd` | Source Code | Registrar or source that confirmed the transaction, such as CAMS or KFINTECH. | VARCHAR(30) | Yes | Unique (combined) |  |
| `src_ref_num` | Source Reference Number | Source's own transaction number. Stops the same transaction from being imported twice. | VARCHAR(200) | Yes | Unique (combined) |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `sip_instl_id` | SIP Instalment Identifier | SIP instalment that led to the transaction. Empty if it did not come from a SIP. | BIGINT | No | FK to sip_instl |  |
| `goal_id` | Goal Identifier | Goal the money was invested for. Empty if there is none. | BIGINT | No | FK to goal |  |

### txn_hist

Earlier versions of txn rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `txn_hist_id` | Transaction History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `txn_id` | Transaction Identifier | Row of the main table (txn) that this old version belongs to. | BIGINT | Yes |  |  |
| `folio_id` | Folio Identifier | Value before the change. Folio the transaction belongs to. | BIGINT | Yes |  |  |
| `schm_id` | Scheme Identifier | Value before the change. Scheme that was bought, redeemed or switched, or that paid IDCW. | BIGINT | Yes |  |  |
| `ord_line_id` | Order Line Identifier | Value before the change. Order line that led to the transaction. Empty if it was not placed here, for example when found in a registrar feed or statement. | BIGINT | No |  |  |
| `txn_typ_cd` | Transaction Type Code | Value before the change. PURCHASE, SIP and SWITCH_IN add units. REDEMPTION and SWITCH_OUT remove them. IDCW is a payout to the investor. | VARCHAR(20) | Yes |  |  |
| `trd_dt` | Trade Date | Value before the change. Date whose NAV was applied to the transaction. | DATE | Yes |  |  |
| `txn_amt` | Transaction Amount | Value before the change. Value of the transaction, in rupees. A reversal by the registrar can be negative. | NUMERIC(18,2) | Yes |  |  |
| `unt_qty` | Unit Quantity | Value before the change. Number of units added or removed. 0 for an IDCW payout; a reversal can be negative. | NUMERIC(18,4) | Yes |  |  |
| `nav_amt` | NAV Amount | Value before the change. NAV applied to the transaction, in rupees for each unit. | NUMERIC(18,6) | No |  |  |
| `src_cd` | Source Code | Value before the change. Registrar or source that confirmed the transaction, such as CAMS or KFINTECH. | VARCHAR(30) | Yes |  |  |
| `src_ref_num` | Source Reference Number | Value before the change. Source's own transaction number. Stops the same transaction from being imported twice. | VARCHAR(200) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `sip_instl_id` | SIP Instalment Identifier | Value before the change. SIP instalment that led to the transaction. Empty if it did not come from a SIP. | BIGINT | No |  |  |
| `goal_id` | Goal Identifier | Value before the change. Goal the money was invested for. Empty if there is none. | BIGINT | No |  |  |

### usr

Login account of everyone who uses the platform: investors, distributors, operations staff and administrators. Investment details are kept in the investor profile, not here. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `usr_id` | User Identifier | Unique number that identifies this user row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_nm` | User Name | Name the person signs in with. Unique, ignoring upper and lower case. | VARCHAR(50) | Yes |  |  |
| `email_addr` | Email Address | Email address of the login account. Unique, ignoring upper and lower case. | VARCHAR(254) | Yes |  |  |
| `mob_num` | Mobile Number | Mobile number of the login account, with country code. Unique. | VARCHAR(16) | Yes |  |  |
| `sts_cd` | Status Code | State of the login account: waiting for verification, active, locked or disabled. | VARCHAR(30) | Yes |  | PENDING_VERIFICATION, ACTIVE, LOCKED, DISABLED |
| `role_cd` | Role Code | What the person may do in the system: investor, distributor (ADVISOR), operations staff or administrator. | VARCHAR(20) | Yes |  | INVESTOR, ADVISOR, OPERATIONS, ADMIN |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `open_id` | Open Identifier | User's identifier at an outside sign-in service. Empty for users who sign in with a password. | VARCHAR(64) | No | Unique |  |
| `full_nm` | Full Name | Name shown for the user. For an investor it is filled in once KYC confirms it, as in ivstr_prfl.full_nm. | VARCHAR(255) | No |  |  |
| `last_lgn_ts` | Last Login Timestamp | When the user last signed in. Empty if they never have. | TIMESTAMPTZ | No |  |  |

### usr_cred

Password of each login account, stored only as a one-way hash. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `usr_cred_id` | User Credential Identifier | Unique number that identifies this user credential row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User this password belongs to. One row per user. | BIGINT | Yes | FK to usr, Unique |  |
| `pwd_hash` | Password Hash | One-way hash of the password. The password itself is never stored. | VARCHAR(255) | Yes |  |  |
| `pwd_chg_ts` | Password Changed Timestamp | When the password was last set or changed. | TIMESTAMPTZ | Yes |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |

### usr_hist

Earlier versions of usr rows. A row is added automatically before each change or deletion, so past values can be shown to auditors and regulators. New in V10.

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `usr_hist_id` | User History Identifier | Unique number of this history row, assigned by the database. | BIGINT | Yes | PK |  |
| `chg_actn_cd` | Changed Action Code | What happened to the main row: UPDATE (changed) or DELETE (removed). | VARCHAR(10) | Yes |  | UPDATE, DELETE |
| `chg_ts` | Changed Timestamp | When the change was made, so these values stopped being current. | TIMESTAMPTZ | Yes |  |  |
| `chg_usr_id` | Changed User Identifier | User or login that made the change. | VARCHAR(32) | Yes |  |  |
| `usr_id` | User Identifier | Row of the main table (usr) that this old version belongs to. | BIGINT | Yes |  |  |
| `usr_nm` | User Name | Value before the change. Name the person signs in with. Unique, ignoring upper and lower case. | VARCHAR(50) | Yes |  |  |
| `email_addr` | Email Address | Value before the change. Email address of the login account. Unique, ignoring upper and lower case. | VARCHAR(254) | Yes |  |  |
| `mob_num` | Mobile Number | Value before the change. Mobile number of the login account, with country code. Unique. | VARCHAR(16) | Yes |  |  |
| `sts_cd` | Status Code | Value before the change. State of the login account: waiting for verification, active, locked or disabled. | VARCHAR(30) | Yes |  |  |
| `role_cd` | Role Code | Value before the change. What the person may do in the system: investor, distributor (ADVISOR), operations staff or administrator. | VARCHAR(20) | Yes |  |  |
| `cre_ts` | Created Timestamp | Value before the change. When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | Value before the change. User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | Value before the change. When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | Value before the change. User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `open_id` | Open Identifier | Value before the change. User's identifier at an outside sign-in service. Empty for users who sign in with a password. | VARCHAR(64) | No |  |  |
| `full_nm` | Full Name | Value before the change. Name shown for the user. For an investor it is filled in once KYC confirms it, as in ivstr_prfl.full_nm. | VARCHAR(255) | No |  |  |
| `last_lgn_ts` | Last Login Timestamp | Value before the change. When the user last signed in. Empty if they never have. | TIMESTAMPTZ | No |  |  |

### usr_sess

One row each time a user signs in on a device or browser. Existing (assumed columns).

| Column | Business name | Definition | Type | Required | Key | Allowed values |
|---|---|---|---|---|---|---|
| `usr_sess_id` | User Session Identifier | Unique number that identifies this user session row, assigned by the database. | BIGINT | Yes | PK |  |
| `usr_id` | User Identifier | User who signed in. | BIGINT | Yes | FK to usr |  |
| `ip_addr` | IP Address | Internet address the user signed in from. | INET | No |  |  |
| `usr_agnt_txt` | User Agent Text | Browser or app and device description sent at sign-in. | VARCHAR(500) | No |  |  |
| `last_seen_ts` | Last Seen Timestamp | When the session was last used. | TIMESTAMPTZ | No |  |  |
| `expr_ts` | Expires Timestamp | When the session ends and the user must sign in again. | TIMESTAMPTZ | Yes |  |  |
| `rvk_ts` | Revoked Timestamp | When the session was ended early, for example by signing out. Empty if it was not. | TIMESTAMPTZ | No |  |  |
| `cre_ts` | Created Timestamp | When the row was created. Filled in automatically. | TIMESTAMPTZ | No |  |  |
| `cre_usr_id` | Created User Identifier | User or process that created the row. | VARCHAR(32) | No |  |  |
| `updt_ts` | Updated Timestamp | When the row was last changed. The application must set it on every change. | TIMESTAMPTZ | No |  |  |
| `updt_usr_id` | Updated User Identifier | User or process that last changed the row. | VARCHAR(32) | No |  |  |
| `pub_id` | Public Identifier | Random identifier of the session used inside sign-in tokens, so the row number is never shown. | VARCHAR(36) | No | Unique |  |
| `rvk_rsn_cd` | Revoked Reason Code | Why the session was ended early, such as signing out. Empty if it was not. | VARCHAR(32) | No |  |  |

# History design

Main tables hold only the current row. Before a row is updated or deleted, a database
trigger copies the old row to a matching `_hist` table. The SQL is in
`migration/V10__history.sql`.

The list of tables is a proposal. Compliance must confirm which records SEBI and other
regulators require, and how long each must be kept.

## Tables with history

| Main table | History table | Why |
|---|---|---|
| `usr` | `usr_hist` | Changes to login name, mobile, email, role and status |
| `prtnr_prfl` | `prtnr_prfl_hist` | Distributor ARN, EUIN and status |
| `ivstr_prfl` | `ivstr_prfl_hist` | Investor identity, tax status and assigned advisor |
| `fmly_grp_mbr` | `fmly_grp_mbr_hist` | Who had access to whose portfolio, and when |
| `onbrd_appl` | `onbrd_appl_hist` | KYC details and status |
| `bnk_acct` | `bnk_acct_hist` | Bank account changes |
| `mndt` | `mndt_hist` | Mandate limits and status |
| `nmne` | `nmne_hist` | Nominee changes and opt-outs |
| `ord`, `ord_line` | `ord_hist`, `ord_line_hist` | Every status an order went through |
| `sip_plan`, `sip_instl` | `sip_plan_hist`, `sip_instl_hist` | SIP changes, pauses, stops and failures |
| `pymt` | `pymt_hist` | Payment status |
| `folio` | `folio_hist` | Folio holding mode and owner |
| `folio_hldr` | `folio_hldr_hist` | Joint holder changes |
| `exch_clnt` | `exch_clnt_hist` | Exchange client codes and their status |
| `txn` | `txn_hist` | Corrections to confirmed transactions |

Not included:

- `cnsnt_rec` is insert only, and `aud_evnt` rows cannot be deleted.
- `onbrd_sts_hist`, `schm_nav_hist` and `ptfl_snpsht` already hold one row per event or day.
- `hldg` can be rebuilt from `txn`.
- `usr_cred` is left out so that old password hashes are not kept.

## Extra columns in each history table

| Business name | Column | Meaning |
|---|---|---|
| (Table) History Identifier | `<table>_hist_id` | Primary key |
| Changed Action Code | `chg_actn_cd` | `UPDATE` or `DELETE` |
| Changed Timestamp | `chg_ts` | When the old row stopped being current |
| Changed User Identifier | `chg_usr_id` | Who made the change |

All other columns are copies of the main table, including encrypted values, which stay
encrypted.

## What the application must do

Set the signed-in user at the start of each transaction, using the user's `usr_id`:

```sql
SELECT set_config('app.usr_id', '1001', true);
```

Without it, an update uses the new `updt_usr_id` if that changed. Otherwise the database
login is stored, which does not identify the person.

## Protection

- History rows cannot be updated, deleted or truncated. The database rejects it.
- An update that changes nothing saves no history.
- If a column is added to a main table but not to its history table, updates to the main
  table fail until it is added. Add the column to both in the same migration.
- The table owner and superusers can switch triggers off. The application must use its own
  login that does not own the tables, has no `TRUNCATE` right, and can only read history.
- `TRUNCATE` on a main table does not save history.

## Useful queries

All versions of one order, oldest first, with the current one last:

```sql
SELECT chg_ts AS valid_until, sts_cd, tot_amt, chg_usr_id
FROM ord_hist WHERE ord_id = 1
UNION ALL
SELECT NULL, sts_cd, tot_amt, NULL
FROM ord WHERE ord_id = 1
ORDER BY valid_until NULLS LAST;
```

An investor's nominees as they were at a given time:

```sql
SELECT DISTINCT ON (nmne_id) nmne_id, full_nm, shr_pct
FROM (
    SELECT nmne_id, full_nm, shr_pct, chg_ts AS valid_until
    FROM nmne_hist
    WHERE ivstr_id = 1 AND cre_ts <= '2027-03-31' AND chg_ts > '2027-03-31'
    UNION ALL
    SELECT nmne_id, full_nm, shr_pct, 'infinity'
    FROM nmne
    WHERE ivstr_id = 1 AND cre_ts <= '2027-03-31'
) v
ORDER BY nmne_id, valid_until;
```

## Open decisions

1. Compliance: the final list of tables and the retention period for each.
2. Compliance: how history fits with privacy rules on erasing personal data.
3. Operations: when to archive or partition large history tables.

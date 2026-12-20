# Surgam Capital PostgreSQL database

Plain SQL for PostgreSQL 17 (local and AWS Aurora).

A local PostgreSQL 17 database, `surgam_dev`, with 71 tables: 17 history tables, the 52 from the Surgam Capital
mobile backend plan, and 2 added later (`exch_clnt`, `folio_hldr`). All names follow the [naming standard](naming/NAMING_STANDARD.md).

## Documents

| File | What it holds |
|---|---|
| [DATA_DICTIONARY.md](DATA_DICTIONARY.md) | Every table and column: meaning, type, keys, allowed values |
| [HISTORY_DESIGN.md](HISTORY_DESIGN.md) | How old versions of regulated records are kept |
| [naming/NAMING_STANDARD.md](naming/NAMING_STANDARD.md) | Naming rules and class words |
| [naming/ABBREVIATIONS.md](naming/ABBREVIATIONS.md) | Business term to abbreviation list |
| `naming/Naming_Standard.xlsx` | All of the above in Excel, with a name converter |
| `naming/abbreviations.csv`, `naming/schema_name_mapping.csv` | The same lists for scripts; the mapping also records the old names |

## SQL files

| File | New tables | Contents |
|---|---|---|
| `local_baseline/V1_to_V4_stand_in.sql` | 21 | Stand-in for the tables that already exist in the backend |
| `migration/V5__research_and_partners.sql` | 5 | Partners, fund extras, content, and new columns on existing tables |
| `migration/V6__investors_family_goals_support.sql` | 10 | Investors, family, goals, support |
| `migration/V7__kyc_and_payment_setup.sql` | 6 | KYC, bank accounts, mandates, nominees |
| `migration/V8__orders_and_sips.sql` | 6 | Exchange client codes, orders, SIPs, payments |
| `migration/V9__portfolio_and_reports.sql` | 6 | Folios, joint holders, transactions, holdings, reports |
| `migration/V10__history.sql` | 17 | History tables and the triggers that fill them |
| `migration/V11__definitions.sql` | | Business definition of every table and column, stored as comments |
| `setup_local.sql` | | Creates `surgam_dev` and runs all of the files above |
| `rebuild_local.sql` | | Deletes and recreates `surgam_dev`; stops if any table has data |
| `sample_data/` | | Fictional sample data for every main table; see below |

## Create the database on another PC

Run this from the repository root, and enter the local `postgres` password:

```powershell
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -X -q -h localhost -U postgres -d postgres -f postgres/setup_local.sql
```

It ends with `tables_created` and `71`. It stops if `surgam_dev` already exists.

## Load sample data

After the tables are created, run this from the repository root:

```powershell
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -X -q -h localhost -U postgres -d surgam_dev -f postgres/sample_data/load_sample_data.sql
```

It ends with `tables_with_sample_data` and `55`: every main table, plus one history table that the
load's own updates fill. It loads all or nothing, and stops if the tables already contain data.

| File | Sample data |
|---|---|
| `01_reference_data.sql` | 3 fund houses, 5 categories, 6 schemes, daily NAVs and index values from June to December 2026, an AMFI import, articles, assistant answers |
| `02_users_and_partners.sql` | 8 users: admin, operations, 2 distributors, 4 investors; commission rates, a family group, consents, audit events |
| `03_kyc_bank_and_mandates.sql` | 4 KYC applications (one under review), bank accounts, mandates, exchange client codes |
| `04_goals_and_support.sql` | 3 goals with their schemes, target asset mix, watchlists, support chats, callback requests |
| `05_folios_orders_and_holdings.sql` | 5 folios (one joint), nominees and an opt-out, 6 orders, 2 SIPs with 7 instalments each, payments, transactions, holdings, December portfolio values, reports |

All people, PANs, bank accounts, fund houses and NAVs are fictional. Emails use `example.com`, and
"encrypted" values are placeholders. The password hashes match no password, so nobody can sign in
with these users until the app sets real credentials.

Once sample data is loaded, `rebuild_local.sql` refuses to run. To start again, delete the database
in psql with `DROP DATABASE surgam_dev WITH (FORCE);`, which also deletes all of its data, then run
`setup_local.sql` and the sample data again.

## Connect

| Setting | Value |
|---|---|
| Host | `localhost` |
| Port | `5432` |
| Database | `surgam_dev` |
| User | `postgres` |

```powershell
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -h localhost -U postgres -d surgam_dev
```

Useful commands: `\dt` lists the tables, `\d ord` describes one, `\q` exits.

## Known limits

- **The 21 existing tables use assumed columns.** The plan names them but does not list their
  columns. Replace the stand-in with the backend's real V1 to V4 migrations.
- **IDs are `BIGINT`, but the mobile backend plan specifies UUID.** The backend code and its real
  V1 to V4 migrations must change to match.
- **Do not point the Spring backend at this database.** Flyway has no record of these tables.
- **V5 to V9 need the standard names.** They do not run on the backend's current tables until
  those are renamed (`users` to `usr`, and so on).
- **The backend code must enforce** goal shares, and nominee shares when given, adding up to 100;
  no nominees and opt-out together on one folio; all joint holders' consent to a nomination; an
  active client code before an order is sent; active mandates for SIPs; and family access only
  when granted.

## Sources for the definitions

The definitions follow terms used by Indian mutual fund distributors. Business and compliance
should still approve them.

| Topic | Source |
|---|---|
| Orders, EUIN, folio, SIP, mandate and allotment fields | [BSE StAR MF web service structure 3.5](https://www.bsestarmf.in/APIFileStructure.pdf) (August 2023), [file structures 4.8](https://bsestarmf.in/WEBFileStructure.pdf) (April 2024) |
| Nominees | [SEBI circular of 29 May 2026](https://nsdl.com/nsdl/2026-08/32%20SEBI%20Circular%20dated%2029%20May%202026.pdf), in force from 1 September 2026 |
| Trail commission | [Taxmann](https://www.taxmann.com/post/blog/mutual-fund-distributor-commission-trail) |
| ARN and EUIN | [Taxmann](https://www.taxmann.com/post/blog/arn-euin-kyd-explained) |
| Cut-off time and NAV | [Taxmann](https://www.taxmann.com/post/blog/mutual-fund-cut-off-time-applicable-nav) |
| Cost after a redemption | [freefincal](https://freefincal.com/after-a-mf-redemption-how-do-i-calculate-the-net-investment/) |
| Risk levels | [SEBI circular of October 2020](https://www.sebi.gov.in/sebi_data/attachdocs/oct-2020/1602580413614.pdf) |
| NAV file | [AMFI NAVAll.txt](https://www.amfiindia.com/spages/NAVAll.txt) |
| Use of the word "advisor" | [AMFI guidance on distributor names](https://www.amfiindia.com/Themes/Theme1/downloads/AMFI_GUIDANCE_ON_MFD_NOMENCLATURE.pdf) |

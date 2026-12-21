# Database naming standard

Every table and column name is built from a plain business name, using one approved
abbreviation per word.

| Business name | Dictionary form | Name in PostgreSQL |
|---|---|---|
| User Identifier | `USR_ID` | `usr_id` |
| Investor Identifier | `IVSTR_ID` | `ivstr_id` |
| Total Amount | `TOT_AMT` | `tot_amt` |
| Order Type Code | `ORD_TYP_CD` | `ord_typ_cd` |
| Next Instalment Date | `NXT_INSTL_DT` | `nxt_instl_dt` |

## Files

| File | Use |
|---|---|
| `abbreviations.csv` | The approved dictionary: business term to abbreviation |
| `ABBREVIATIONS.md` | The same dictionary as a readable page |
| `Naming_Standard.xlsx` | Everything in Excel, with a name converter |
| `schema_name_mapping.csv` | Change record: each old name, business name and standard name |
| `api_name_mapping.csv` | Each API table and column, and its standard name |

In the dictionary, `also_covers` lists other forms that share the abbreviation
(Orders uses `ORD`). For acronyms it gives the full form.

## Basis

The name structure follows the naming principles of **ISO/IEC 11179-5**: what the data
is about (object class), which characteristic (property), and what kind of value it
holds (representation term, called a class word here).

ISO does not publish a list of abbreviations. The ones here are common data-modelling
abbreviations plus choices made for this project, such as `IVSTR`.

## Rules

1. **Start with the business name**, in singular English: "Order Type Code", not "type".
2. **Order the words** as subject, description, class word: `ORD` + `TYP` + `CD`.
3. **Use the dictionary for every word.** One word has one abbreviation, and one
   abbreviation has one meaning. Never invent a variant such as `AMNT` for `AMT`.
4. **End every column with a class word** (see Class words). Never use a class word alone:
   `usr_id`, not `id`.
5. **Use lower case with underscores in PostgreSQL.** It folds unquoted names to lower
   case, so upper-case names would need quotes in every query. The dictionary is in
   upper case only for readability.
6. **Use singular words in every table and column name**: User, not Users. Do not add
   prefixes such as `tbl_`.
7. **Name the primary key after its table, plus `_id`**: User Identifier is `usr_id` in
   table `usr`. A foreign key is the referenced entity plus `_id`: `usr_id`, `schm_id`. If a table refers to the same entity twice, add the role first:
   `prm_ivstr_id`.
8. **Keep names to 30 characters or fewer.** PostgreSQL allows 63 bytes; the shorter limit
   leaves room for index and constraint names.
9. **Do not use SQL reserved words** such as `user`, `order` or `desc` as a whole name.
10. **Keep acronyms as they are**: `NAV`, `SIP`, `KYC`, `PAN`.
11. **Use `BIGINT GENERATED ALWAYS AS IDENTITY` for every primary key**, and `BIGINT` for
    every foreign key. Do not use UUID keys.
12. **End every table with the four audit columns, in this order**: `cre_ts`, `cre_usr_id`,
    `updt_ts`, `updt_usr_id`.
13. **Name a history table after its main table, plus `_hist`**: `ord_hist` for `ord`.
14. **Write numbers as digits, never as words**: One is `1`, Two is `2`, Twelve is `12`. Put
    an underscore on each side: `rtn_1_yr_pct`, `pan_last_4_num`. For a number that takes
    two words, type the digits in the business name: "24", not "Twenty Four".
15. **Never start a name with a digit.** PostgreSQL would need quotes around it in every
    query. Put the number after the word it describes: `rtn_1_yr_pct`, not `1_yr_rtn_pct`.
16. **Use one short form for each period, whatever its ending**: Day and Daily `DY`, Week
    and Weekly `WK`, Month and Monthly `MO`, Quarter and Quarterly `QTR`, Year, Yearly and
    Annual `YR`. Hour is `HR`.
17. **Give related forms of a word the same abbreviation**: Class and Classification are
    both `CLS`, as Order and Orders are both `ORD`. List the other forms in `also_covers`.
18. **Define every column in plain English**, saying what it means to the business and what an
    empty value means. Add it as `COMMENT ON COLUMN` in the migration that creates the column.

## Audit columns

| Business name | Dictionary form | PostgreSQL definition |
|---|---|---|
| Created Timestamp | `CRE_TS` | `cre_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP` |
| Created User Identifier | `CRE_USR_ID` | `cre_usr_id VARCHAR(32)` |
| Updated Timestamp | `UPDT_TS` | `updt_ts TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP` |
| Updated User Identifier | `UPDT_USR_ID` | `updt_usr_id VARCHAR(32)` |

The defaults apply only when a row is inserted. On every update, the application must set
`updt_ts` and `updt_usr_id`.

## Class words

| Class word | Ends in | Use for | PostgreSQL type |
|---|---|---|---|
| Identifier | `_id` | Keys and external IDs | `BIGINT` for our own keys; `VARCHAR` for IDs from outside providers |
| Code | `_cd` | A value from a fixed or published list, including status and type | `VARCHAR` |
| Name | `_nm` | Names of people, funds, places | `VARCHAR` |
| Number | `_num` | Numbers used as labels or positions: folio, phone, line | `VARCHAR` or integer |
| Amount | `_amt` | Money in INR | `NUMERIC(18,2)`; NAV is `NUMERIC(18,6)` |
| Quantity | `_qty` | Measured quantities, such as fund units | `NUMERIC(18,4)` |
| Count | `_cnt` | Whole-number counts | `INTEGER` |
| Percent | `_pct` | Percentages, where 12.5 means 12.5% | `NUMERIC(8,5)` |
| Rate, Value, Score | `_rt`, `_val`, `_scr` | Rates, index values, match scores | `NUMERIC` |
| Date | `_dt` | A calendar date | `DATE` |
| Timestamp | `_ts` | A moment in time, in UTC | `TIMESTAMPTZ` |
| Time | `_tm` | A time of day | `TIME` |
| Year | `_yr` | A calendar year | `SMALLINT` |
| Indicator | `_ind` | True or false | `BOOLEAN` |
| Text, Description | `_txt`, `_desc` | Free text | `VARCHAR` or `TEXT` |
| Address | `_addr` | Email and IP addresses | `VARCHAR` or `INET` |
| Hash | `_hash` | One-way hashes | `VARCHAR` |
| JSON | `_json` | Structured documents | `JSONB` |

## Other database objects

| Object | Pattern | Example |
|---|---|---|
| Primary key | `pk_<table>` | `pk_ord` |
| Foreign key | `fk_<table>_<column>` | `fk_ord_ivstr_id` |
| Unique constraint or index | `ux_<table>_<columns>` | `ux_folio_amc_id_folio_num` |
| Index | `ix_<table>_<columns>` | `ix_ord_ivstr_id` |
| Check constraint | `ck_<table>_<column>`, plus a suffix if the column has two | `ck_sip_plan_sip_dy_num` |
| Trigger | `trg_<table>_<purpose>` | `trg_ord_no_del` |

## Standards for stored values

| Data | Standard | Example |
|---|---|---|
| Currency | ISO 4217 | `INR` |
| Country | ISO 3166-1 alpha-2 | `IN` |
| Language | ISO 639-1 | `en`, `hi`, `mr` |
| Dates in files and APIs | ISO 8601 | `2026-12-12` |
| Security identifier | ISO 6166 (ISIN) | 12 characters |

## Adding a new word

1. Search both `business_term` and `also_covers` for the word or a synonym.
2. If it is missing, use a widely known abbreviation if there is one.
3. Otherwise keep the first letter, drop later vowels and repeated letters, and aim for
   3 to 6 characters. Short words may stay whole (`goal`, `plan`). Numbers and periods
   follow rules 14 to 16 instead.
4. Check that the abbreviation is not already taken, then add one row to
   `abbreviations.csv` before using it in a migration.

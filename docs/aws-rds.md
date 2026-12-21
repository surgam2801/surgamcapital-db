# Running Surgam's database on AWS RDS

Target: **RDS for PostgreSQL 18 in Mumbai (`ap-south-1`)**, Graviton instances, data, backups and
logs kept in India. Nothing here has been created yet: AWS resources are made only once the owner approves the cost.

## Stages

| Stage | Instance | Storage | Availability | About |
| --- | --- | --- | --- | --- |
| Beta | `db.t4g.micro` | 20 GB gp3, encrypted | Single-AZ | Rs 1.5k a month |
| Launch | `db.t4g.medium` or `db.m7g.large` | 50 GB gp3, autoscaling on | Multi-AZ | Rs 13k a month |
| Growth | `db.m7g.large` and up, plus a read replica for reports | as needed | Multi-AZ | Rs 56k a month |

Estimates are from the hosting analysis of 14 Dec 2026 at Rs 93 to the dollar; check the AWS
pricing page before ordering. Move to Aurora only if failover must take under 30 seconds or the
data passes about 1 TB.

## Settings to choose when creating it

- Engine PostgreSQL 18 (latest minor), auto minor version upgrade on, maintenance window at night IST.
- Master password managed in **AWS Secrets Manager** (`--manage-master-user-password`). Nobody types it into code or chat.
- Storage encrypted with a KMS key. Deletion protection on.
- Automated backups kept **35 days** (the RDS maximum) for point-in-time restore. Copy snapshots to
  Hyderabad (`ap-south-2`) for disaster recovery.
- Private subnets only, **not publicly accessible**. The security group allows port 5432 only from the API's security group.
- Custom parameter group (family `postgres18`):
  - `rds.force_ssl = 1` (the default on recent versions; keep it)
  - `log_min_duration_statement = 500` (log queries slower than 0.5 s)
  - `log_connections = 1`, `log_disconnections = 1`
  - `timezone = UTC`
- Export the `postgresql` log to CloudWatch Logs in `ap-south-1`. Turn on Database Insights / Performance Insights.
- Database name `surgamcapital`.

## After it is created

1. Download the CA bundle that signs RDS certificates and ship it with the API:
   `https://truststore.pki.rds.amazonaws.com/ap-south-1/ap-south-1-bundle.pem`
   (or the `global/global-bundle.pem` one).
2. From a machine inside the VPC (a bastion or an ECS one-off task), create the database and users:
   ```bash
   ADMIN_URL="postgres://<master>@<endpoint>:5432/postgres?sslmode=verify-full&sslrootcert=ap-south-1-bundle.pem" \
     scripts/bootstrap.sh
   ```
   Store the three new passwords in Secrets Manager, one secret each.
3. Create the tables as `surgam_owner`, then fix up the rights:
   ```bash
   psql "postgres://surgam_owner:...@<endpoint>:5432/surgamcapital?sslmode=verify-full&sslrootcert=ap-south-1-bundle.pem" -X -q -f postgres/create_tables.sql
   OWNER_URL="postgres://surgam_owner:...@<endpoint>:5432/surgamcapital?sslmode=verify-full&sslrootcert=ap-south-1-bundle.pem" scripts/after-migrate.sh
   ```
4. Run the API as `surgam_app`:
   `DATABASE_URL=postgres://surgam_app:...@<endpoint>:5432/surgamcapital` and `DATABASE_CA_FILE=<path to the bundle>`.

When a later version changes tables, run its new migration file as `surgam_owner`, then `after-migrate.sh`, before the
new API version starts. `create_tables.sql` is only for an empty database.

## Restore drill

Once a quarter: restore the latest snapshot to a new instance (or a point in time), point a test
copy of the API at it and check that sign-in and a few portfolios work, note how long it took, then delete it. Write the result in
this file. The DPDP Rules' security duties apply from about May 2027, so the first drill should be
done before launch.

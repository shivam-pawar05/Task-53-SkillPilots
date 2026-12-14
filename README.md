# Encryption Compliance Audit

Oracle script that audits encrypted columns and reports compliance status.

## Files
| File | Step | Purpose |
|---|---|---|
| `01_query_encrypted_columns.sql` | 1 | Query `DBA_ENCRYPTED_COLUMNS` for encrypted objects |
| `02_baseline_and_compare.sql` | 2 | Create baseline table of required columns, results table, comparison query |
| `03_generate_csv_report.sql` | 3 | Procedure `ENC_COMPLIANCE_AUDIT` that writes the compliance CSV |
| `04_schedule_weekly.sql` | 4 | `DBMS_SCHEDULER` job running every Sunday at 02:00 |
| `run_all.sql` | - | Runs all steps in order |

## Prerequisites
- `GRANT SELECT ON sys.dba_encrypted_columns TO <audit_user>;` (direct grant)
- Directory object: `CREATE DIRECTORY enc_rpt_dir AS '/path/to/reports';` and `GRANT READ, WRITE ON DIRECTORY enc_rpt_dir TO <audit_user>;`
- `CREATE JOB` privilege for the scheduler

## Usage
1. Edit the sample baseline rows in `02_baseline_and_compare.sql`.
2. Run `@run_all.sql` in SQL*Plus.
3. Find the CSV (`enc_compliance_YYYYMMDD_HH24MISS.csv`) in the directory path.

## Status values
- `COMPLIANT`: required column is encrypted
- `NON_COMPLIANT`: required column is NOT encrypted
- `UNLISTED`: encrypted column not in the baseline

## Sample CSV
```
RUN_DATE,OWNER,TABLE_NAME,COLUMN_NAME,REQUIRED,ENCRYPTED,ENCRYPTION_ALG,STATUS
2026-12-14 02:00:00,SALES,CUSTOMERS,EMAIL,Y,N,N/A,NON_COMPLIANT
2026-12-14 02:00:00,HR,EMPLOYEES,SSN,Y,Y,AES 192 bits key,COMPLIANT
```

-- Run all steps in order (SQL*Plus)
SET SERVEROUTPUT ON
@01_query_encrypted_columns.sql
@02_baseline_and_compare.sql
@03_generate_csv_report.sql
@04_schedule_weekly.sql
EXEC enc_compliance_audit;

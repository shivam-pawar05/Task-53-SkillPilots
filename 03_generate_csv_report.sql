-- Step 3: Generate compliance CSV report (procedure using UTL_FILE)

-- One-time setup (as DBA): directory for reports
-- CREATE OR REPLACE DIRECTORY enc_rpt_dir AS '/u01/app/reports';
-- GRANT READ, WRITE ON DIRECTORY enc_rpt_dir TO <audit_user>;

CREATE OR REPLACE PROCEDURE enc_compliance_audit (
  p_dir IN VARCHAR2 DEFAULT 'ENC_RPT_DIR'
) AS
  v_run   DATE := SYSDATE;
  v_file  UTL_FILE.FILE_TYPE;
  v_name  VARCHAR2(100) := 'enc_compliance_' || TO_CHAR(v_run, 'YYYYMMDD_HH24MISS') || '.csv';
  v_total NUMBER := 0;
  v_bad   NUMBER := 0;
BEGIN
  -- Compare baseline vs actual and store results
  INSERT INTO enc_compliance_results
    (run_date, owner, table_name, column_name, required_flag, encrypted_flag, encryption_alg, status)
  SELECT v_run,
         NVL(r.owner, e.owner),
         NVL(r.table_name, e.table_name),
         NVL(r.column_name, e.column_name),
         CASE WHEN r.column_name IS NOT NULL THEN 'Y' ELSE 'N' END,
         CASE WHEN e.column_name IS NOT NULL THEN 'Y' ELSE 'N' END,
         e.encryption_alg,
         CASE
           WHEN r.column_name IS NOT NULL AND e.column_name IS NOT NULL THEN 'COMPLIANT'
           WHEN r.column_name IS NOT NULL AND e.column_name IS NULL     THEN 'NON_COMPLIANT'
           ELSE 'UNLISTED'
         END
  FROM   audit_required_cols r
  FULL OUTER JOIN (SELECT * FROM dba_encrypted_columns
                   WHERE owner NOT IN ('SYS','SYSTEM')) e
         ON  e.owner = r.owner
         AND e.table_name = r.table_name
         AND e.column_name = r.column_name;
  COMMIT;

  -- Write CSV
  v_file := UTL_FILE.FOPEN(p_dir, v_name, 'w', 32767);
  UTL_FILE.PUT_LINE(v_file, 'RUN_DATE,OWNER,TABLE_NAME,COLUMN_NAME,REQUIRED,ENCRYPTED,ENCRYPTION_ALG,STATUS');

  FOR rec IN (SELECT * FROM enc_compliance_results
              WHERE run_date = v_run
              ORDER BY status DESC, owner, table_name, column_name)
  LOOP
    UTL_FILE.PUT_LINE(v_file,
         TO_CHAR(rec.run_date, 'YYYY-MM-DD HH24:MI:SS') || ',' ||
         rec.owner || ',' || rec.table_name || ',' || rec.column_name || ',' ||
         rec.required_flag || ',' || rec.encrypted_flag || ',' ||
         NVL(rec.encryption_alg, 'N/A') || ',' || rec.status);
    v_total := v_total + 1;
    IF rec.status = 'NON_COMPLIANT' THEN v_bad := v_bad + 1; END IF;
  END LOOP;

  UTL_FILE.PUT_LINE(v_file, '');
  UTL_FILE.PUT_LINE(v_file, 'SUMMARY,Total rows,' || v_total || ',Non-compliant,' || v_bad);
  UTL_FILE.FCLOSE(v_file);

  DBMS_OUTPUT.PUT_LINE('Report written: ' || v_name || ' | non-compliant: ' || v_bad);
EXCEPTION
  WHEN OTHERS THEN
    IF UTL_FILE.IS_OPEN(v_file) THEN UTL_FILE.FCLOSE(v_file); END IF;
    RAISE;
END enc_compliance_audit;
/

-- Test run
-- SET SERVEROUTPUT ON
-- EXEC enc_compliance_audit;

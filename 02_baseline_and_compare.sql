-- Step 2: Baseline list of required columns + comparison

-- Baseline: columns that MUST be encrypted (edit the sample rows)
CREATE TABLE audit_required_cols (
  owner        VARCHAR2(128) NOT NULL,
  table_name   VARCHAR2(128) NOT NULL,
  column_name  VARCHAR2(128) NOT NULL,
  CONSTRAINT pk_audit_required_cols PRIMARY KEY (owner, table_name, column_name)
);

INSERT INTO audit_required_cols VALUES ('HR',    'EMPLOYEES', 'SSN');
INSERT INTO audit_required_cols VALUES ('HR',    'EMPLOYEES', 'SALARY');
INSERT INTO audit_required_cols VALUES ('SALES', 'CUSTOMERS', 'CREDIT_CARD_NO');
INSERT INTO audit_required_cols VALUES ('SALES', 'CUSTOMERS', 'EMAIL');
COMMIT;

-- Results table (history of each weekly run)
CREATE TABLE enc_compliance_results (
  run_date        DATE,
  owner           VARCHAR2(128),
  table_name      VARCHAR2(128),
  column_name     VARCHAR2(128),
  required_flag   VARCHAR2(1),     -- Y = in baseline
  encrypted_flag  VARCHAR2(1),     -- Y = found in DBA_ENCRYPTED_COLUMNS
  encryption_alg  VARCHAR2(30),
  status          VARCHAR2(20)     -- COMPLIANT / NON_COMPLIANT / UNLISTED
);

-- Comparison logic (preview)
SELECT NVL(r.owner, e.owner)             AS owner,
       NVL(r.table_name, e.table_name)   AS table_name,
       NVL(r.column_name, e.column_name) AS column_name,
       CASE WHEN r.column_name IS NOT NULL THEN 'Y' ELSE 'N' END AS required_flag,
       CASE WHEN e.column_name IS NOT NULL THEN 'Y' ELSE 'N' END AS encrypted_flag,
       e.encryption_alg,
       CASE
         WHEN r.column_name IS NOT NULL AND e.column_name IS NOT NULL THEN 'COMPLIANT'
         WHEN r.column_name IS NOT NULL AND e.column_name IS NULL     THEN 'NON_COMPLIANT'
         ELSE 'UNLISTED'
       END AS status
FROM   audit_required_cols r
FULL OUTER JOIN dba_encrypted_columns e
       ON  e.owner = r.owner
       AND e.table_name = r.table_name
       AND e.column_name = r.column_name;

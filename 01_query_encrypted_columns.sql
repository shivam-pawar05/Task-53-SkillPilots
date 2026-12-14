-- Step 1: Query DBA_ENCRYPTED_COLUMNS for encrypted objects
-- Run as a DBA, or as a user granted:
--   GRANT SELECT ON sys.dba_encrypted_columns TO <audit_user>;   (direct grant, needed for PL/SQL)

SET LINESIZE 200 PAGESIZE 100
COL owner FORMAT A20
COL table_name FORMAT A30
COL column_name FORMAT A30

SELECT owner,
       table_name,
       column_name,
       encryption_alg,
       salt,
       integrity_alg
FROM   dba_encrypted_columns
WHERE  owner NOT IN ('SYS','SYSTEM')
ORDER  BY owner, table_name, column_name;

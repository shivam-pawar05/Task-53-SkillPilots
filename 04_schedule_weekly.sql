-- Step 4: Schedule the audit to run weekly (Sunday 02:00) with DBMS_SCHEDULER

BEGIN
  DBMS_SCHEDULER.CREATE_JOB (
    job_name        => 'ENC_COMPLIANCE_WEEKLY_JOB',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'ENC_COMPLIANCE_AUDIT',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=WEEKLY; BYDAY=SUN; BYHOUR=2; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Weekly encrypted-column compliance audit and CSV report'
  );
END;
/

-- Verify
SELECT job_name, enabled, state, next_run_date
FROM   user_scheduler_jobs
WHERE  job_name = 'ENC_COMPLIANCE_WEEKLY_JOB';

-- Run immediately for testing
-- EXEC DBMS_SCHEDULER.RUN_JOB('ENC_COMPLIANCE_WEEKLY_JOB');

-- Check run history
-- SELECT log_date, status, additional_info
-- FROM user_scheduler_job_run_details
-- WHERE job_name = 'ENC_COMPLIANCE_WEEKLY_JOB' ORDER BY log_date DESC;

-- Remove job
-- EXEC DBMS_SCHEDULER.DROP_JOB('ENC_COMPLIANCE_WEEKLY_JOB');

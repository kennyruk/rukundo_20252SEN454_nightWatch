-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Never replace a job that already belongs to this schema.
DECLARE
  l_exists PLS_INTEGER;
  l_enabled user_scheduler_jobs.enabled%TYPE;
  l_next TIMESTAMP WITH TIME ZONE;
BEGIN
  SELECT COUNT(*) INTO l_exists FROM user_scheduler_jobs WHERE job_name='NW_NIGHTLY_MONITOR';
  IF l_exists=0 THEN
    l_next := FROM_TZ(CAST(TRUNC(CAST((SYSTIMESTAMP AT TIME ZONE 'Africa/Kigali') AS DATE)) + 1 AS TIMESTAMP), 'Africa/Kigali');
    DBMS_SCHEDULER.CREATE_JOB(job_name=>'NW_NIGHTLY_MONITOR',
      job_type=>'PLSQL_BLOCK', job_action=>'BEGIN pr_nightly_monitor; END;',
      start_date=>l_next, repeat_interval=>'FREQ=DAILY;BYHOUR=0;BYMINUTE=15;BYSECOND=0',
      enabled=>FALSE, auto_drop=>FALSE, comments=>'Night Watch source reconciliation, Kigali time');
  END IF;
  SELECT enabled INTO l_enabled FROM user_scheduler_jobs WHERE job_name='NW_NIGHTLY_MONITOR';
  IF l_enabled<>'TRUE' THEN
    DBMS_SCHEDULER.SET_ATTRIBUTE('NW_NIGHTLY_MONITOR','store_output',TRUE);
    DBMS_SCHEDULER.ENABLE('NW_NIGHTLY_MONITOR');
  END IF;
END;
/
SELECT job_name, enabled, state, next_run_date FROM user_scheduler_jobs WHERE job_name='NW_NIGHTLY_MONITOR';

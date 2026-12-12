-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
DECLARE
  l_count NUMBER;
  l_before NUMBER;
  l_after NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_count FROM vw_nw_encounters v JOIN vw_clean_approach c ON c.id=v.id
  WHERE v.severity='HIGH';
  IF l_count<>1354 THEN RAISE_APPLICATION_ERROR(-20906,'Expected 1354 HIGH source events'); END IF;
  SELECT COUNT(*) INTO l_count FROM vw_nw_encounters v JOIN vw_clean_approach c ON c.id=v.id
  WHERE v.severity='WATCH';
  IF l_count<>2260 THEN RAISE_APPLICATION_ERROR(-20906,'Expected 2260 WATCH source events'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS 1,354 HIGH and 2,260 WATCH from the original source.');
  SELECT COUNT(*) INTO l_before FROM alert;
  nw_policy.set_test_date(DATE '2027-01-05');
  pr_nightly_monitor;
  nw_policy.set_test_date(DATE '2027-01-03');
  pr_nightly_monitor;
  nw_policy.set_test_date(NULL);
  SELECT COUNT(*) INTO l_after FROM alert;
  IF l_before<>l_after THEN RAISE_APPLICATION_ERROR(-20906,'Unexpected change in alert total'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS reconciled data unchanged across weekday and weekend scans.');
  SELECT COUNT(*) INTO l_count FROM user_scheduler_jobs WHERE job_name='NW_NIGHTLY_MONITOR' AND enabled='TRUE';
  IF l_count<>1 THEN RAISE_APPLICATION_ERROR(-20906,'Nightly job missing or disabled'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS nightly job enabled. Inspect job history after its first scheduled run.');
EXCEPTION WHEN OTHERS THEN nw_policy.set_test_date(NULL); RAISE;
END;
/
SELECT * FROM vw_nw_health;
SELECT job_name, state, last_start_date, next_run_date FROM user_scheduler_jobs WHERE job_name='NW_NIGHTLY_MONITOR';
SELECT log_date,status,output FROM user_scheduler_job_run_details
WHERE job_name='NW_NIGHTLY_MONITOR' ORDER BY log_date DESC FETCH FIRST 5 ROWS ONLY;

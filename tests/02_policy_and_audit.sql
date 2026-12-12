-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
DECLARE
  l_before NUMBER;
  l_found NUMBER;
  l_utc TIMESTAMP := TIMESTAMP '2027-01-03 12:00:00';
  l_allowed DATE := DATE '2027-01-03';  -- Sunday
  l_weekday DATE := DATE '2027-01-05';  -- Tuesday
  l_holiday DATE := DATE '2027-01-02';  -- Saturday and a listed public holiday
  PROCEDURE check_result(p_ok BOOLEAN, p_note VARCHAR2) IS
  BEGIN
    IF p_ok IS NULL OR NOT p_ok THEN RAISE_APPLICATION_ERROR(-20903,'FAIL ' || p_note); END IF;
    DBMS_OUTPUT.PUT_LINE('PASS ' || p_note);
  END;
  PROCEDURE deny(p_op VARCHAR2, p_sql VARCHAR2, p_reason VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    RAISE_APPLICATION_ERROR(-20903,'Expected DENIED for ' || p_op);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20200 OR INSTR(SQLERRM,p_reason) = 0 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS ' || p_op || ' -> ' || SQLERRM);
  END;
BEGIN
  SELECT NVL(MAX(audit_id),0) INTO l_before FROM audit_log;
  check_result(nw_policy.upcoming_start(DATE '2026-12-31') = DATE '2027-01-01',
    'December planning window moves into January of the next year');
  check_result(nw_policy.holiday_in_upcoming(l_holiday,DATE '2026-12-31'),
    'January holiday belongs to the upcoming month when planned in December');
  check_result(NOT nw_policy.holiday_in_upcoming(l_holiday,DATE '2027-01-01'),
    'January holiday is outside the upcoming month when planned in January');
  SAVEPOINT phase6_fixtures;

  nw_policy.set_test_date(l_allowed);
  INSERT INTO asteroid VALUES ('NW-POLICY-PARENT');

  nw_policy.set_test_date(l_weekday);
  deny('weekday INSERT', q'[INSERT INTO close_approach (id,designation) VALUES ('NW-POLICY','NW-POLICY-PARENT')]', 'Weekday');
  deny('weekday UPDATE', q'[UPDATE close_approach SET distance_au=0 WHERE id='NW-POLICY']', 'Weekday');
  deny('weekday DELETE', q'[DELETE FROM close_approach WHERE id='NW-POLICY']', 'Weekday');
  deny('weekday simple trigger', q'[INSERT INTO asteroid VALUES ('NW-POLICY-DENIED')]', 'Weekday');

  nw_policy.set_test_date(l_holiday);
  deny('weekend holiday INSERT', q'[INSERT INTO close_approach (id,designation) VALUES ('NW-POLICY','NW-POLICY-PARENT')]', 'Public holiday');

  nw_policy.set_test_date(l_allowed);
  INSERT INTO close_approach (id,designation,approach_utc,distance_au)
  VALUES ('NW-POLICY','NW-POLICY-PARENT',l_utc,0.001);
  SELECT COUNT(*) INTO l_found FROM alert WHERE approach_id = 'NW-POLICY' AND severity = 'HIGH';
  check_result(l_found = 1, 'Sunday insert succeeded and the compound trigger generated an alert');
  UPDATE close_approach SET distance_au = 0.004 WHERE id = 'NW-POLICY';
  SELECT COUNT(*) INTO l_found FROM alert WHERE approach_id = 'NW-POLICY' AND severity = 'WATCH';
  check_result(l_found = 1, 'distance update refreshed the alert without a mutating-table error');
  DELETE FROM close_approach WHERE id = 'NW-POLICY';
  ROLLBACK TO phase6_fixtures;

  SELECT COUNT(*) INTO l_found FROM audit_log
  WHERE audit_id > l_before AND database_user = SYS_CONTEXT('USERENV','SESSION_USER')
    AND pdb_name = SYS_CONTEXT('USERENV','CON_NAME') AND table_name = 'CLOSE_APPROACH'
    AND (
      (effective_date = l_weekday AND result = 'DENIED' AND operation IN ('INSERT','UPDATE','DELETE'))
      OR (effective_date = l_holiday AND operation = 'INSERT' AND result = 'DENIED')
      OR (effective_date = l_allowed AND result = 'ALLOWED' AND operation IN ('INSERT','UPDATE','DELETE'))
    );
  check_result(l_found = 7, 'all seven approach attempts remain in the audit after rollback');
  SELECT COUNT(*) INTO l_found FROM asteroid WHERE designation IN ('NW-POLICY-PARENT','NW-POLICY-DENIED');
  check_result(l_found = 0, 'fixture data rolled back');
  -- A quote and SQL-looking text must be searched as a literal designation.
  check_result(fn_nearest_approach(q'[2025 UC11' OR 'x'='x]') IS NULL,
    'quote-bearing SQL input was treated as a single value');
  check_result(fn_nearest_approach('2025 UC11') IS NOT NULL,
    'valid designation still resolves after the security test');
  nw_policy.set_test_date(NULL);
EXCEPTION
  WHEN OTHERS THEN
    nw_policy.set_test_date(NULL);
    RAISE;
END;
/

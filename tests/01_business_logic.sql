-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
DECLARE
  l_id close_approach.id%TYPE := ' NW-PLSQL-1 ';
  l_severity risk_rule.severity%TYPE;
  l_limit risk_rule.max_au%TYPE;
  l_alert alert.alert_id%TYPE;
  l_status alert.status%TYPE;
  l_rows PLS_INTEGER;
  l_count PLS_INTEGER;
  l_expected PLS_INTEGER;
  PROCEDURE check_result(p_ok BOOLEAN,p_message VARCHAR2) IS
  BEGIN
    IF p_ok IS NULL OR NOT p_ok THEN RAISE_APPLICATION_ERROR(-20902,'FAIL ' || p_message); END IF;
    DBMS_OUTPUT.PUT_LINE('PASS ' || p_message);
  END;
  PROCEDURE expect_error(p_label VARCHAR2, p_sql VARCHAR2, p_code NUMBER) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    RAISE_APPLICATION_ERROR(-20902,'Expected rejection ' || p_label);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> p_code THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS ' || p_label || ' -> ' || SQLERRM);
  END;
BEGIN
  SAVEPOINT phase5_fixtures;
  SELECT max_au INTO l_limit FROM risk_rule WHERE severity = 'HIGH';
  check_result(fn_distance_ld(1) BETWEEN 389 AND 390, '1 AU converts to about 389 lunar distances');
  check_result(fn_distance_ld(0) = 0 AND fn_distance_ld(NULL) IS NULL, 'zero and unknown distance');
  expect_error('negative distance conversion', 'DECLARE n NUMBER; BEGIN n := fn_distance_ld(-1); END;', -20101);
  check_result(fn_severity(l_limit/2) = 'HIGH', 'severity lookup inside threshold');
  check_result(fn_severity(l_limit) = 'HIGH', 'inclusive HIGH boundary');
  check_result(fn_severity(1) IS NULL AND fn_severity(NULL) IS NULL, 'no applicable threshold or measurement');
  expect_error('negative severity input', 'DECLARE s VARCHAR2(10); BEGIN s := fn_severity(-1); END;', -20101);

  pr_record_approach(l_id,'NW-PLSQL-PARENT',TIMESTAMP '2026-12-31 00:00:00',l_limit,l_severity);
  check_result(l_id = 'NW-PLSQL-1' AND l_severity = 'HIGH', 'record approach trims ID and returns matching severity');
  check_result(fn_nearest_approach('NW-PLSQL-PARENT') = l_id, 'lookup returns the recorded approach');
  check_result(fn_nearest_approach(' NW-PLSQL-PARENT ') = l_id, 'lookup trims input');
  check_result(fn_nearest_approach('NW-MISSING') IS NULL, 'lookup returns NULL for absent designation');
  expect_error('blank designation', 'DECLARE id VARCHAR2(110); BEGIN id := fn_nearest_approach(NULL); END;', -20103);
  BEGIN
    pr_record_approach(l_id,'NW-PLSQL-ROLLED-BACK',TIMESTAMP '2026-12-31 00:00:00',l_limit,l_severity);
    RAISE_APPLICATION_ERROR(-20902,'Expected duplicate approach rejection');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20108 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS duplicate encounter -> ' || SQLERRM);
  END;
  SELECT COUNT(*) INTO l_count FROM asteroid WHERE designation = 'NW-PLSQL-ROLLED-BACK';
  check_result(l_count = 0, 'rollback removed the new parent inserted before the duplicate failure');
  expect_error('negative distance for new approach', q'[DECLARE id VARCHAR2(110) := 'NW-PLSQL-BAD'; s VARCHAR2(10);
      BEGIN pr_record_approach(id,'NW-PLSQL-PARENT',TIMESTAMP '2026-12-31 00:00:00',-1,s); END;]', -20107);

  SELECT alert_id INTO l_alert FROM alert WHERE approach_id = 'NW-PLSQL-1';
  pr_acknowledge_alert(l_alert,l_status);
  check_result(l_status = 'ACKNOWLEDGED','acknowledge OPEN alert');
  pr_acknowledge_alert(l_alert,l_status);
  check_result(l_status = 'ACKNOWLEDGED','acknowledgement is repeatable');
  expect_error('invalid alert ID', 'DECLARE s VARCHAR2(12); BEGIN pr_acknowledge_alert(0,s); END;', -20109);
  expect_error('missing alert ID', 'DECLARE s VARCHAR2(12); BEGIN pr_acknowledge_alert(999999999,s); END;', -20110);

  SELECT COUNT(*) INTO l_expected FROM close_approach c
  WHERE EXISTS (SELECT 1 FROM risk_rule r WHERE c.distance_au <= r.max_au);
  check_result(fn_severity(0.005) = 'WATCH' AND fn_severity(0.005001) IS NULL, 'WATCH upper boundary and first outside value');
  check_result(fn_severity(0.002001) = 'WATCH', 'priority switches above HIGH');
  pr_refresh_alerts(500,l_rows);
  SELECT COUNT(*) INTO l_count FROM alert a JOIN close_approach c ON c.id=a.approach_id
  JOIN risk_rule r ON r.severity=a.severity WHERE c.distance_au <= r.max_au;
  check_result(l_count = l_expected,'bulk refresh created one alert per qualifying encounter');
  -- Test the minimum with a single-row cursor instead of auditing 7,747 empty merges.
  DECLARE
    l_total PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO l_total FROM close_approach;
    IF l_total > 0 THEN
      night_watch_pkg.sync_ids(nw_approach_ids(l_id),l_rows);
    END IF;
  END;
  check_result(l_rows = 0,'single-ID refresh is idempotent');
  pr_refresh_alerts(5000,l_rows);
  check_result(l_rows = 0,'maximum batch size and repeat refresh');
  expect_error('batch too large', 'DECLARE n PLS_INTEGER; BEGIN pr_refresh_alerts(5001,n); END;', -20106);
  expect_error('invalid batch size', 'DECLARE n PLS_INTEGER; BEGIN pr_refresh_alerts(0,n); END;', -20106);
  night_watch_pkg.sync_ids(nw_approach_ids(),l_rows);
  check_result(l_rows = 0,'package accepts an empty collection');
  expect_error('uninitialized collection',
    'DECLARE ids nw_approach_ids; n PLS_INTEGER; BEGIN night_watch_pkg.sync_ids(ids,n); END;', -20105);

  ROLLBACK TO phase5_fixtures;
  SELECT COUNT(*) INTO l_count FROM close_approach WHERE id = 'NW-PLSQL-1';
  check_result(l_count = 0,'caller rollback removes fixtures');
END;
/

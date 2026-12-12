-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PACKAGE BODY nw_policy AS
  g_test_date DATE;

  FUNCTION effective_date RETURN DATE IS
  BEGIN
    RETURN COALESCE(g_test_date,
                    TRUNC(CAST((SYSTIMESTAMP AT TIME ZONE 'Africa/Kigali') AS DATE)));
  END effective_date;

  FUNCTION upcoming_start(p_as_of IN DATE) RETURN DATE IS
  BEGIN
    RETURN TRUNC(TRUNC(p_as_of,'MM') + 32,'MM');
  END upcoming_start;

  FUNCTION holiday_in_upcoming(p_day IN DATE, p_as_of IN DATE) RETURN BOOLEAN IS
    l_start DATE := upcoming_start(p_as_of);
    l_day DATE := TRUNC(p_day);
    l_name holidays.holiday_name%TYPE;
  BEGIN
    IF l_day IS NULL OR l_start IS NULL OR l_day < l_start OR l_day >= upcoming_start(l_start) THEN
      RETURN FALSE;
    END IF;
    SELECT holiday_name INTO l_name FROM holidays WHERE holiday_date = l_day;
    RETURN TRUE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN FALSE;
  END holiday_in_upcoming;

  FUNCTION denied_reason(p_day IN DATE) RETURN VARCHAR2 IS
    l_day DATE := TRUNC(p_day);
  BEGIN
    IF l_day IS NULL THEN RAISE_APPLICATION_ERROR(-20201, 'Supply a policy date.'); END IF;
    -- The active calendar was prepared in the preceding month.
    IF holiday_in_upcoming(l_day, TRUNC(l_day,'MM') - 1) THEN
      RETURN 'Public holiday';
    ELSIF l_day - TRUNC(l_day,'IW') BETWEEN 0 AND 4 THEN
      RETURN 'Weekday (Monday through Friday)';
    END IF;
    RETURN NULL;
  END denied_reason;

  PROCEDURE set_test_date(p_day IN DATE) IS
  BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'KENNY_ADMIN' THEN
      RAISE_APPLICATION_ERROR(-20202, 'Only the owner can set the local test clock.');
    END IF;
    g_test_date := TRUNC(p_day);
  END set_test_date;

  PROCEDURE log_attempt(p_table VARCHAR2, p_op VARCHAR2, p_day DATE, p_reason VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO audit_log (
      database_user, attempted_at, effective_date, pdb_name, table_name, operation, result, reason
    ) VALUES (
      SYS_CONTEXT('USERENV','SESSION_USER'), SYSTIMESTAMP, p_day,
      SYS_CONTEXT('USERENV','CON_NAME'), p_table, p_op,
      CASE WHEN p_reason IS NULL THEN 'ALLOWED' ELSE 'DENIED' END,
      COALESCE(p_reason,'Weekend without a listed holiday')
    );
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END log_attempt;

  PROCEDURE enforce_statement(p_table IN VARCHAR2, p_operation IN VARCHAR2) IS
    l_day DATE := effective_date;
    l_reason VARCHAR2(200);
  BEGIN
    l_reason := denied_reason(l_day);
    log_attempt(p_table,p_operation,l_day,l_reason);
    IF l_reason IS NOT NULL THEN
      RAISE_APPLICATION_ERROR(-20200, p_operation || ' on ' || p_table || ' denied: ' || l_reason);
    END IF;
  END enforce_statement;
END nw_policy;
/

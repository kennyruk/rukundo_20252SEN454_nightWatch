-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run as KENNY_ADMIN. All traced changes are rolled back; policy audit attempts remain.
SET SERVEROUTPUT ON
COLUMN value FORMAT A1000
SET LINESIZE 1000
ALTER SESSION SET tracefile_identifier = 'NW_ROW';
DECLARE
  l_rows PLS_INTEGER := 0;
BEGIN
  nw_policy.set_test_date(DATE '2027-01-03');
  SAVEPOINT nw_trace_tx;
  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
  FOR r IN (SELECT alert_id FROM alert WHERE status='OPEN' ORDER BY alert_id FETCH FIRST 100 ROWS ONLY) LOOP
    UPDATE /* NW_TRACE_ROW */ alert SET status = 'ACKNOWLEDGED' WHERE alert_id = r.alert_id;
    l_rows := l_rows + SQL%ROWCOUNT;
  END LOOP;
  ROLLBACK TO nw_trace_tx;
  DBMS_SESSION.SESSION_TRACE_DISABLE;
  nw_policy.set_test_date(NULL);
  DBMS_OUTPUT.PUT_LINE('Row-by-row transaction changed then rolled back ' || l_rows || ' alerts.');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_SESSION.SESSION_TRACE_DISABLE;
    ROLLBACK TO nw_trace_tx;
    nw_policy.set_test_date(NULL);
    RAISE;
END;
/
SET HEADING OFF
SET FEEDBACK OFF
SET PAGESIZE 0
SET TERMOUT OFF
SPOOL trace/row_trace_path.txt REPLACE
SELECT value FROM v$diag_info WHERE name = 'Default Trace File';
SPOOL OFF
SET HEADING ON
SET FEEDBACK ON
SET PAGESIZE 100
SET TERMOUT ON


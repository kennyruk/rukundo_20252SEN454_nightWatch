-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run as KENNY_ADMIN. All traced changes are rolled back; policy audit attempts remain.
SET SERVEROUTPUT ON
COLUMN value FORMAT A1000
SET LINESIZE 1000
ALTER SESSION SET tracefile_identifier = 'NW_BULK';
DECLARE
  l_rows PLS_INTEGER;
BEGIN
  nw_policy.set_test_date(DATE '2027-01-03');
  SAVEPOINT nw_trace_tx;
  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
  UPDATE /* NW_TRACE_BULK */ alert SET status = 'ACKNOWLEDGED'
  WHERE alert_id IN (SELECT alert_id FROM alert WHERE status='OPEN' ORDER BY alert_id FETCH FIRST 100 ROWS ONLY);
  l_rows := SQL%ROWCOUNT;
  ROLLBACK TO nw_trace_tx;
  DBMS_SESSION.SESSION_TRACE_DISABLE;
  nw_policy.set_test_date(NULL);
  DBMS_OUTPUT.PUT_LINE('Set-based transaction changed then rolled back ' || l_rows || ' alerts.');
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
SPOOL trace/bulk_trace_path.txt REPLACE
SELECT value FROM v$diag_info WHERE name = 'Default Trace File';
SPOOL OFF
SET HEADING ON
SET FEEDBACK ON
SET PAGESIZE 100
SET TERMOUT ON
CLEAR COLUMNS
SET LINESIZE 220

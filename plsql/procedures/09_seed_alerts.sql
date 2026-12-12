-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run once after the Phase V objects compile and before enabling Phase VI restrictions.
SET SERVEROUTPUT ON
DECLARE
  l_changed PLS_INTEGER;
BEGIN
  pr_refresh_alerts(500,l_changed);
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Committed initial alert population. Rows changed: ' || l_changed);
END;
/

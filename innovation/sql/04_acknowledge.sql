-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
DECLARE
  l_state VARCHAR2(12);
BEGIN
  kenny_admin.pr_acknowledge_alert(TO_NUMBER(:alert_key),l_state);
  DBMS_OUTPUT.PUT_LINE('{"state":"'||l_state||'"}');
  COMMIT;
EXCEPTION WHEN OTHERS THEN ROLLBACK; RAISE;
END;
/

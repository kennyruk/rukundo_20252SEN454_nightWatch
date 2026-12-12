-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Only bind variables carry form values. The caller binds typed text prior to this block.
DECLARE
  l_id VARCHAR2(110 CHAR) := :event_id;
  l_category VARCHAR2(10);
  l_result VARCHAR2(2048);
BEGIN
  kenny_admin.pr_record_approach(l_id,:designation,
    TO_TIMESTAMP(:when_text,'FXYYYY-MM-DD"T"HH24:MI:SS'),TO_NUMBER(:au_text),l_category);
  SELECT JSON_OBJECT('id' VALUE l_id,'level' VALUE l_category) INTO l_result FROM dual;
  DBMS_OUTPUT.PUT_LINE(l_result);
  COMMIT;
EXCEPTION WHEN OTHERS THEN ROLLBACK; RAISE;
END;
/

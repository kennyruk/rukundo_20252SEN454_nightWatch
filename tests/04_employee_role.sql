-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS connected_as,
       SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYSTIMESTAMP AS captured_at FROM dual;
DECLARE
  l_id VARCHAR2(110) := 'NW-EMPLOYEE-EVIDENCE';
  l_severity VARCHAR2(10);
BEGIN
  kenny_admin.pr_record_approach(l_id,'NW-EMPLOYEE-PARENT',TIMESTAMP '2027-01-03 12:00:00',0.001,l_severity);
  IF l_severity IS NULL OR l_severity <> 'HIGH' THEN
    RAISE_APPLICATION_ERROR(-20905, 'The employee procedure returned an unexpected result.');
  END IF;
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('PASS employee procedure allowed under today''s calendar; fixture rolled back.');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -20200 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('PASS employee procedure reached the policy and was denied: ' || SQLERRM);
END;
/

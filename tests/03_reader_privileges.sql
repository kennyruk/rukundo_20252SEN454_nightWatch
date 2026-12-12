-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS connected_as,
       SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYSTIMESTAMP AS captured_at FROM dual;
SELECT COUNT(*) AS readable_approaches FROM kenny_admin.vw_approach_report;
BEGIN
  EXECUTE IMMEDIATE q'[UPDATE kenny_admin.close_approach SET distance_au = 0 WHERE id = 'NW-PERMISSION-TEST']';
  RAISE_APPLICATION_ERROR(-20904, 'Reader was incorrectly granted UPDATE.');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -1031 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('PASS reader UPDATE denied by Oracle privileges: ' || SQLERRM);
END;
/

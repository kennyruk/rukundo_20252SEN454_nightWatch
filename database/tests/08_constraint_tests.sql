-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
DECLARE
  l_status alert.status%TYPE;
  PROCEDURE expect_error(p_label VARCHAR2, p_sql VARCHAR2, p_code NUMBER) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    RAISE_APPLICATION_ERROR(-20900, 'Expected rejection: ' || p_label);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> p_code THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS ' || p_label || ': ' || SQLERRM);
  END;
BEGIN
  SAVEPOINT constraint_demo;
  INSERT INTO asteroid (designation) VALUES ('NW-CK-TEST');
  INSERT INTO catalogue_object (designation,id) VALUES ('NW-CK-TEST','NW-CK-TEST');
  INSERT INTO asteroid (designation) VALUES ('NW-UQ-TEST');
  expect_error('PK', q'[INSERT INTO asteroid VALUES ('NW-CK-TEST')]', -1);
  expect_error('NOT NULL', 'INSERT INTO asteroid (designation) VALUES (NULL)', -1400);
  expect_error('UNIQUE', q'[INSERT INTO catalogue_object (designation,id) VALUES ('NW-UQ-TEST','NW-CK-TEST')]', -1);
  expect_error('FOREIGN KEY', q'[INSERT INTO close_approach (id,designation) VALUES ('NW-MISSING','NW-NO-PARENT')]', -2291);
  expect_error('CHECK', q'[UPDATE catalogue_object SET neo='X' WHERE designation='NW-CK-TEST']', -2290);
  INSERT INTO alert (severity) VALUES ('HIGH') RETURNING status INTO l_status;
  IF l_status IS NULL OR l_status <> 'OPEN' THEN RAISE_APPLICATION_ERROR(-20900, 'Wrong status default'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS DEFAULT sets ' || l_status || ' when omitted');
  ROLLBACK TO constraint_demo;
END;
/

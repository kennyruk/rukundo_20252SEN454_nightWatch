-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
DECLARE
  l_count NUMBER;
  l_id alert.alert_id%TYPE;
BEGIN
  SAVEPOINT referential_demo;
  INSERT INTO asteroid VALUES ('NW-CASCADE');
  INSERT INTO physical_properties (designation) VALUES ('NW-CASCADE');
  DELETE FROM asteroid WHERE designation = 'NW-CASCADE';
  SELECT COUNT(*) INTO l_count FROM physical_properties WHERE designation = 'NW-CASCADE';
  IF l_count <> 0 THEN RAISE_APPLICATION_ERROR(-20900, 'Cascade failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS CASCADE: the physical snapshot was deleted');

  INSERT INTO asteroid VALUES ('NW-REFERENTIAL');
  INSERT INTO close_approach (id,designation) VALUES ('NW-SET-NULL','NW-REFERENTIAL');
  INSERT INTO alert (approach_id,severity) VALUES ('NW-SET-NULL','HIGH') RETURNING alert_id INTO l_id;
  BEGIN
    DELETE FROM asteroid WHERE designation = 'NW-REFERENTIAL';
    RAISE_APPLICATION_ERROR(-20900, 'NO ACTION failed');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -2292 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS NO ACTION: ' || SQLERRM);
  END;
  DELETE FROM close_approach WHERE id = 'NW-SET-NULL';
  SELECT COUNT(*) INTO l_count FROM alert WHERE alert_id = l_id AND approach_id IS NULL;
  IF l_count <> 1 THEN RAISE_APPLICATION_ERROR(-20900, 'SET NULL failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS SET NULL: alert retained without an approach link');
  ROLLBACK TO referential_demo;
END;
/

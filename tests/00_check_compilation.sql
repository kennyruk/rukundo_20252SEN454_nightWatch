-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
-- Recompile invalid dependants of replaced views or packages on a repeat build.
BEGIN
  DBMS_UTILITY.COMPILE_SCHEMA(schema => USER, compile_all => FALSE);
END;
/
SELECT name, type, line, position, text FROM user_errors
WHERE attribute = 'ERROR' ORDER BY name, type, sequence;
SELECT object_name, object_type, status FROM user_objects
WHERE object_type IN ('PACKAGE','PACKAGE BODY','FUNCTION','PROCEDURE','TRIGGER','VIEW')
ORDER BY object_type, object_name;
DECLARE
  l_invalid NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_invalid FROM user_objects WHERE status = 'INVALID';
  IF l_invalid > 0 THEN RAISE_APPLICATION_ERROR(-20901, 'At least one schema object is invalid. See USER_ERRORS.'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: all schema objects are valid.');
END;
/

-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run against the project PDB as SYSDBA. SQL Developer's DBA panel is the brief's fallback.
SET SERVEROUTPUT ON
BEGIN
  IF SYS_CONTEXT('USERENV','CON_NAME') <> 'D_20252SEN454_KENNY_NWATCH_DB' THEN
    RAISE_APPLICATION_ERROR(-20005, 'Run as SYSDBA inside the Night Watch PDB.');
  END IF;
  DBMS_XDB_CONFIG.SETHTTPSPORT(5554);
  DBMS_OUTPUT.PUT_LINE('EM Express HTTPS port: ' || DBMS_XDB_CONFIG.GETHTTPSPORT);
END;
/

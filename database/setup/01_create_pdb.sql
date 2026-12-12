-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
ALTER SESSION SET CONTAINER = CDB$ROOT;

DECLARE
  l_exists PLS_INTEGER;
  l_destination VARCHAR2(4000);
  l_system_file VARCHAR2(4000);
BEGIN
  SELECT COUNT(*) INTO l_exists FROM v$pdbs WHERE name = 'D_20252SEN454_KENNY_NWATCH_DB';
  IF l_exists = 0 THEN
    SELECT value INTO l_destination FROM v$parameter WHERE name = 'db_create_file_dest';
    IF l_destination IS NULL THEN
      SELECT name INTO l_system_file FROM v$datafile WHERE con_id = 1 AND file# = 1;
      l_destination := SUBSTR(l_system_file, 1,
        GREATEST(INSTR(l_system_file, '/', -1), INSTR(l_system_file, CHR(92), -1)));
    END IF;
    IF l_destination IS NULL THEN
      RAISE_APPLICATION_ERROR(-20001, 'Set DB_CREATE_FILE_DEST in your local CDB before creating the PDB.');
    END IF;
    EXECUTE IMMEDIATE 'CREATE PLUGGABLE DATABASE d_20252sen454_kenny_nwatch_db '
      || 'ADMIN USER kenny_admin IDENTIFIED BY "&admin_password" ROLES = (DBA) '
      || 'CREATE_FILE_DEST = ' || DBMS_ASSERT.ENQUOTE_LITERAL(l_destination);
  END IF;
END;
/

DECLARE
  l_mode v$pdbs.open_mode%TYPE;
BEGIN
  SELECT open_mode INTO l_mode FROM v$pdbs WHERE name = 'D_20252SEN454_KENNY_NWATCH_DB';
  IF l_mode = 'MOUNTED' THEN
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE d_20252sen454_kenny_nwatch_db OPEN READ WRITE';
  ELSIF l_mode <> 'READ WRITE' THEN
    RAISE_APPLICATION_ERROR(-20002, 'Open the project PDB in READ WRITE mode first.');
  END IF;
END;
/
ALTER PLUGGABLE DATABASE d_20252sen454_kenny_nwatch_db SAVE STATE;
ALTER SYSTEM REGISTER;

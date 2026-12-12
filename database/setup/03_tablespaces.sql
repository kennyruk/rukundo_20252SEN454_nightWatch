-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run in the Night Watch PDB. Existing tablespaces are preserved.
SET SERVEROUTPUT ON
DECLARE
  PROCEDURE create_if_missing(p_name VARCHAR2, p_ddl VARCHAR2) IS
    l_count PLS_INTEGER;
    l_dest VARCHAR2(4000);
    l_file VARCHAR2(4000);
    l_sql VARCHAR2(4000) := p_ddl;
  BEGIN
    SELECT COUNT(*) INTO l_count FROM dba_tablespaces WHERE tablespace_name = UPPER(p_name);
    IF l_count = 0 THEN
      SELECT value INTO l_dest FROM v$parameter WHERE name='db_create_file_dest';
      IF l_dest IS NULL THEN
        SELECT file_name INTO l_file FROM dba_data_files WHERE tablespace_name='SYSTEM' AND ROWNUM=1;
        l_dest := SUBSTR(l_file,1,GREATEST(INSTR(l_file,CHR(92),-1),INSTR(l_file,'/',-1)));
        IF l_dest IS NULL THEN RAISE_APPLICATION_ERROR(-20007,'Cannot locate PDB data files.'); END IF;
        l_sql := REPLACE(l_sql, 'FILE SIZE', 'FILE ' ||
          DBMS_ASSERT.ENQUOTE_LITERAL(l_dest||p_name||'01.dbf') || ' SIZE');
      END IF;
      EXECUTE IMMEDIATE l_sql;
      DBMS_OUTPUT.PUT_LINE('Created ' || UPPER(p_name));
    ELSE
      DBMS_OUTPUT.PUT_LINE('Already exists: ' || UPPER(p_name));
    END IF;
  END;
BEGIN
  IF SYS_CONTEXT('USERENV','CON_NAME') <> 'D_20252SEN454_KENNY_NWATCH_DB' THEN
    RAISE_APPLICATION_ERROR(-20005, 'Run this script inside the Night Watch PDB.');
  END IF;
  create_if_missing('nightwatch_data',
    'CREATE TABLESPACE nightwatch_data DATAFILE SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G');
  create_if_missing('nightwatch_idx',
    'CREATE TABLESPACE nightwatch_idx DATAFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M');
  create_if_missing('nightwatch_temp',
    'CREATE TEMPORARY TABLESPACE nightwatch_temp TEMPFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M');
END;
/
ALTER USER kenny_admin DEFAULT TABLESPACE nightwatch_data TEMPORARY TABLESPACE nightwatch_temp
  QUOTA UNLIMITED ON nightwatch_data QUOTA UNLIMITED ON nightwatch_idx;

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'KENNY_ADMIN';

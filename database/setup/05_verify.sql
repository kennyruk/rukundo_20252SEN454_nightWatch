-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET LINESIZE 220
COLUMN pdb_name FORMAT A32
COLUMN tablespace_name FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYSTIMESTAMP AS captured_at FROM dual;
SELECT name AS pdb_name, open_mode, restricted FROM v$pdbs WHERE con_id = SYS_CONTEXT('USERENV','CON_ID');
SELECT username, default_tablespace, temporary_tablespace FROM dba_users WHERE username = 'KENNY_ADMIN';
SELECT tablespace_name, max_bytes FROM dba_ts_quotas WHERE username = 'KENNY_ADMIN' ORDER BY tablespace_name;
SELECT tablespace_name, ROUND(bytes/1048576) AS current_mb, autoextensible,
       ROUND(increment_by * block_size / 1048576) AS next_mb, ROUND(maxbytes/1048576) AS max_mb
FROM (
  SELECT tablespace_name, bytes, autoextensible, increment_by, maxbytes FROM dba_data_files
  UNION ALL
  SELECT tablespace_name, bytes, autoextensible, increment_by, maxbytes FROM dba_temp_files
) f JOIN dba_tablespaces t USING (tablespace_name)
WHERE tablespace_name IN ('NIGHTWATCH_DATA','NIGHTWATCH_IDX','NIGHTWATCH_TEMP')
ORDER BY tablespace_name;
SELECT name, log_mode, open_mode FROM v$database;
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee='KENNY_ADMIN' AND granted_role='DBA';
DECLARE
  l_ok PLS_INTEGER;
BEGIN
  SELECT COUNT(DISTINCT f.tablespace_name) INTO l_ok FROM (
    SELECT tablespace_name,bytes,autoextensible,increment_by,maxbytes FROM dba_data_files
    UNION ALL
    SELECT tablespace_name,bytes,autoextensible,increment_by,maxbytes FROM dba_temp_files
  ) f JOIN dba_tablespaces t ON t.tablespace_name=f.tablespace_name
  WHERE f.tablespace_name IN ('NIGHTWATCH_DATA','NIGHTWATCH_IDX','NIGHTWATCH_TEMP')
    AND f.autoextensible='YES' AND f.increment_by*t.block_size=10*1048576
    AND f.bytes>=1048576*CASE WHEN f.tablespace_name='NIGHTWATCH_DATA' THEN 100 ELSE 50 END
    AND f.maxbytes=1048576*CASE WHEN f.tablespace_name='NIGHTWATCH_DATA' THEN 1024 ELSE 500 END;
  IF l_ok<>3 THEN RAISE_APPLICATION_ERROR(-20008,'Check Phase III tablespace sizes and autoextend. Existing files were preserved.'); END IF;
  SELECT COUNT(*) INTO l_ok FROM dba_users u
  WHERE username='KENNY_ADMIN' AND default_tablespace='NIGHTWATCH_DATA' AND temporary_tablespace='NIGHTWATCH_TEMP'
    AND EXISTS (SELECT 1 FROM dba_role_privs WHERE grantee=u.username AND granted_role='DBA')
    AND 2=(SELECT COUNT(*) FROM dba_ts_quotas WHERE username=u.username
           AND tablespace_name IN ('NIGHTWATCH_DATA','NIGHTWATCH_IDX') AND max_bytes=-1);
  IF l_ok<>1 THEN RAISE_APPLICATION_ERROR(-20009,'Review admin tablespaces, role and quotas.'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS Phase III file settings, DBA role and unlimited project quotas.');
END;
/

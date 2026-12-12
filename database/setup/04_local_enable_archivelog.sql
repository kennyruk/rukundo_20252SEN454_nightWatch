-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- All PDBs share the CDB's online redo logs.
-- The archive mode and archiving destinations belong to the CDB.
-- A single PDB cannot enable archiving independently.
-- Run from SQL*Plus on the student's own local Oracle XE installation.
WHENEVER SQLERROR EXIT FAILURE
WHENEVER OSERROR EXIT FAILURE
SET VERIFY OFF
SET SERVEROUTPUT ON
SET LINESIZE 190
ALTER SESSION SET CONTAINER = CDB$ROOT;

DECLARE
  l_name v$database.name%TYPE;
  l_mode v$database.log_mode%TYPE;
BEGIN
  SELECT name, log_mode INTO l_name, l_mode FROM v$database;
  IF l_name <> 'XE' THEN
    RAISE_APPLICATION_ERROR(-20004, 'This script targets the local XE instance.');
  ELSIF l_mode <> 'NOARCHIVELOG' THEN
    RAISE_APPLICATION_ERROR(-20004, 'XE is already archiving. Run 05_verify.sql for evidence.');
  END IF;
END;
/

SPOOL screenshots/phase3_local_archivelog.log REPLACE
PROMPT Before the change
SELECT name, log_mode, open_mode, SYSTIMESTAMP AS captured_at FROM v$database;
-- Set a local destination only when neither a destination nor an FRA is configured.
DECLARE
  l_dest NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_dest FROM v$parameter
  WHERE (name IN ('log_archive_dest','db_recovery_file_dest') OR REGEXP_LIKE(name,'^log_archive_dest_[0-9]+$'))
    AND value IS NOT NULL;
  IF l_dest=0 THEN
    EXECUTE IMMEDIATE 'ALTER SYSTEM SET log_archive_dest_1=' ||
      DBMS_ASSERT.ENQUOTE_LITERAL('LOCATION=&archive_dir') || ' SCOPE=BOTH';
  END IF;
END;
/
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

PROMPT After the change
ARCHIVE LOG LIST
SELECT name, log_mode, open_mode, SYSTIMESTAMP AS captured_at FROM v$database;
SELECT name AS pdb_name, open_mode FROM v$pdbs
WHERE name = 'D_20252SEN454_KENNY_NWATCH_DB';
SPOOL OFF


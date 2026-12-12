-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- The CDB instance writes online redo for transactions from all of its containers.
-- The online redo log groups, archiver mode and mount state belong to the CDB.
-- A PDB shares those logs, so it cannot switch its own ARCHIVELOG mode independently.
-- Use 04_local_enable_archivelog.sql only on the student's isolated local installation.
SELECT name, log_mode, open_mode FROM v$database;

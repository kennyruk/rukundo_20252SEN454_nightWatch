-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run as SYSDBA. At the stage_dir prompt, enter the full directory path without quotes.
-- The directory must already contain catalogue.csv and approach.csv.
SET VERIFY OFF
ALTER SESSION SET CONTAINER = d_20252sen454_kenny_nwatch_db;
CREATE OR REPLACE DIRECTORY nw_stage_dir AS '&stage_dir';
GRANT READ ON DIRECTORY nw_stage_dir TO kenny_admin;

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, directory_name, directory_path
FROM dba_directories
WHERE directory_name = 'NW_STAGE_DIR';

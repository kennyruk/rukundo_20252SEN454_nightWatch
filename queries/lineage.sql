-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Follow the 69230 Hermes observation from both text sources into all five Phase II tables.
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYSTIMESTAMP AS captured_at FROM dual;
SELECT * FROM stg_catalogue WHERE TRIM(pdes)='69230';
SELECT * FROM stg_approach WHERE id='69230|1942-04-26';
SELECT * FROM asteroid WHERE designation='69230';
SELECT * FROM catalogue_object WHERE designation='69230';
SELECT * FROM physical_properties WHERE designation='69230';
SELECT * FROM orbit_solution WHERE designation='69230';
SELECT * FROM close_approach WHERE id='69230|1942-04-26';
SELECT * FROM alert WHERE approach_id='69230|1942-04-26';

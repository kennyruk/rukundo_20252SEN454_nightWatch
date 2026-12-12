-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run as KENNY_ADMIN from the project root.
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON
SPOOL tests/results/owner.log REPLACE
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS connected_as, SYSTIMESTAMP AS captured_at
FROM dual;

@tests/00_check_compilation.sql
BEGIN
  IF SYS_CONTEXT('USERENV','CON_NAME') <> 'D_20252SEN454_KENNY_NWATCH_DB' THEN
    RAISE_APPLICATION_ERROR(-20005, 'Open the Night Watch PDB before running the owner tests.');
  END IF;
  nw_policy.set_test_date(DATE '2027-01-03');
END;
/
-- The policy is already installed, so use a private Sunday clock for write fixtures.
@database/tests/08_constraint_tests.sql
@database/tests/09_cascade_tests.sql
@database/tests/10_validation.sql
@tests/01_business_logic.sql
BEGIN
  nw_policy.set_test_date(NULL);
END;
/

@tests/02_policy_and_audit.sql
@queries/audit_log.sql
@queries/phase4_reports.sql
@queries/lineage.sql
@plsql/analytics/01_closest_per_asteroid.sql
@plsql/analytics/02_previous_approach.sql
@plsql/analytics/03_running_encounters.sql
@plsql/analytics/04_next_approach.sql
SPOOL OFF
PROMPT NW_SUITE_COMPLETE

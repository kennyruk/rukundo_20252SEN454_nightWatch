-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
COLUMN database_user FORMAT A20
COLUMN table_name FORMAT A24
COLUMN reason FORMAT A40
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYSTIMESTAMP AS captured_at FROM dual;
SELECT audit_id, database_user, attempted_at, effective_date, table_name, operation, result, reason
FROM audit_log ORDER BY audit_id DESC FETCH FIRST 25 ROWS ONLY;

SELECT database_user, table_name, operation, result, COUNT(*) AS attempts
FROM audit_log GROUP BY database_user, table_name, operation, result
ORDER BY database_user, table_name, operation, result;

SELECT holiday_date, holiday_name
FROM holidays
WHERE holiday_date >= nw_policy.upcoming_start(nw_policy.effective_date())
  AND holiday_date < nw_policy.upcoming_start(nw_policy.upcoming_start(nw_policy.effective_date()))
ORDER BY holiday_date;

-- Revisit the controlled owner cases after trace activity has moved the general log on.
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, database_user, attempted_at, effective_date,
       table_name, operation, result, reason
FROM audit_log
WHERE table_name='CLOSE_APPROACH' AND database_user='KENNY_ADMIN'
  AND effective_date IN (DATE '2027-01-02', DATE '2027-01-03', DATE '2027-01-05')
ORDER BY audit_id DESC FETCH FIRST 7 ROWS ONLY;

-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Connect to the Night Watch PDB as the schema owner.
CREATE ROLE nw_employee;
CREATE ROLE nw_reader;
CREATE USER nw_employee_test IDENTIFIED BY "&employee_password";
CREATE USER nw_reader_test IDENTIFIED BY "&reader_password";
GRANT CREATE SESSION TO nw_employee_test, nw_reader_test;
GRANT nw_employee TO nw_employee_test;
GRANT nw_reader TO nw_reader_test;
GRANT SELECT ON vw_approach_report TO nw_employee, nw_reader;
GRANT SELECT ON vw_approach_monthly TO nw_employee, nw_reader;
GRANT SELECT ON vw_open_alerts TO nw_employee, nw_reader;
GRANT EXECUTE ON pr_record_approach TO nw_employee;
GRANT EXECUTE ON pr_acknowledge_alert TO nw_employee;
GRANT EXECUTE ON fn_nearest_approach TO nw_employee;
GRANT EXECUTE ON fn_distance_ld TO nw_employee;
GRANT SELECT ON close_approach TO nw_reader;
-- No employee or reader receives direct table writes, scheduler access, or the policy package.

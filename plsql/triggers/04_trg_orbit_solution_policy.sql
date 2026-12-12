-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_orbit_solution_policy
BEFORE INSERT OR UPDATE OR DELETE ON orbit_solution
BEGIN
  IF INSERTING THEN nw_policy.enforce_statement('ORBIT_SOLUTION','INSERT');
  ELSIF UPDATING THEN nw_policy.enforce_statement('ORBIT_SOLUTION','UPDATE');
  ELSE nw_policy.enforce_statement('ORBIT_SOLUTION','DELETE');
  END IF;
END;
/

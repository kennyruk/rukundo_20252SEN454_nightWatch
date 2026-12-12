-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_asteroid_policy
BEFORE INSERT OR UPDATE OR DELETE ON asteroid
BEGIN
  IF INSERTING THEN nw_policy.enforce_statement('ASTEROID','INSERT');
  ELSIF UPDATING THEN nw_policy.enforce_statement('ASTEROID','UPDATE');
  ELSE nw_policy.enforce_statement('ASTEROID','DELETE');
  END IF;
END;
/

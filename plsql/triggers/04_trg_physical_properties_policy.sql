-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_physical_properties_policy
BEFORE INSERT OR UPDATE OR DELETE ON physical_properties
BEGIN
  IF INSERTING THEN nw_policy.enforce_statement('PHYSICAL_PROPERTIES','INSERT');
  ELSIF UPDATING THEN nw_policy.enforce_statement('PHYSICAL_PROPERTIES','UPDATE');
  ELSE nw_policy.enforce_statement('PHYSICAL_PROPERTIES','DELETE');
  END IF;
END;
/

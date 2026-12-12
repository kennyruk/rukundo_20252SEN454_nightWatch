-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_catalogue_object_policy
BEFORE INSERT OR UPDATE OR DELETE ON catalogue_object
BEGIN
  IF INSERTING THEN nw_policy.enforce_statement('CATALOGUE_OBJECT','INSERT');
  ELSIF UPDATING THEN nw_policy.enforce_statement('CATALOGUE_OBJECT','UPDATE');
  ELSE nw_policy.enforce_statement('CATALOGUE_OBJECT','DELETE');
  END IF;
END;
/

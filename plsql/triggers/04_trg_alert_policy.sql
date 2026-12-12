-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_alert_policy
BEFORE INSERT OR UPDATE OR DELETE ON alert
BEGIN
  IF INSERTING THEN nw_policy.enforce_statement('ALERT','INSERT');
  ELSIF UPDATING THEN nw_policy.enforce_statement('ALERT','UPDATE');
  ELSE nw_policy.enforce_statement('ALERT','DELETE');
  END IF;
END;
/

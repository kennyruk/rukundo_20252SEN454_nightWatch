-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_risk_rule_policy
BEFORE INSERT OR UPDATE OR DELETE ON risk_rule
BEGIN
  IF INSERTING THEN nw_policy.enforce_statement('RISK_RULE','INSERT');
  ELSIF UPDATING THEN nw_policy.enforce_statement('RISK_RULE','UPDATE');
  ELSE nw_policy.enforce_statement('RISK_RULE','DELETE');
  END IF;
END;
/

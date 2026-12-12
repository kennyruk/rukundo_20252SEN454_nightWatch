-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE TRIGGER trg_close_approach_policy
FOR INSERT OR UPDATE OR DELETE ON close_approach
COMPOUND TRIGGER
  g_ids nw_approach_ids := nw_approach_ids();

  BEFORE STATEMENT IS
  BEGIN
    IF INSERTING THEN nw_policy.enforce_statement('CLOSE_APPROACH','INSERT');
    ELSIF UPDATING THEN nw_policy.enforce_statement('CLOSE_APPROACH','UPDATE');
    ELSE nw_policy.enforce_statement('CLOSE_APPROACH','DELETE');
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    IF INSERTING OR UPDATING('DISTANCE_AU') THEN
      g_ids.EXTEND;
      g_ids(g_ids.LAST) := :NEW.id;
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    l_changed PLS_INTEGER;
  BEGIN
    IF g_ids.COUNT > 0 THEN
      night_watch_pkg.sync_ids(g_ids, l_changed);
    END IF;
  END AFTER STATEMENT;
END trg_close_approach_policy;
/

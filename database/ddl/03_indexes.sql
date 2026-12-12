-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Run after loading so both plans use the same data.
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'CLOSE_APPROACH', CASCADE => TRUE);
END;
/

EXPLAIN PLAN SET STATEMENT_ID = 'NW_BEFORE' FOR
SELECT id FROM close_approach WHERE distance_au < 0.00006;
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','NW_BEFORE','BASIC +PREDICATE'));

CREATE INDEX idx_close_approach_des_date
  ON close_approach (designation, approach_utc) TABLESPACE nightwatch_idx;
CREATE INDEX idx_close_approach_distance
  ON close_approach (distance_au) TABLESPACE nightwatch_idx;
CREATE INDEX idx_alert_severity ON alert (severity) TABLESPACE nightwatch_idx;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'CLOSE_APPROACH', CASCADE => TRUE);
END;
/
EXPLAIN PLAN SET STATEMENT_ID = 'NW_AFTER' FOR
SELECT id FROM close_approach WHERE distance_au < 0.00006;
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','NW_AFTER','BASIC +PREDICATE'));
ROLLBACK;

-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PACKAGE BODY night_watch_pkg AS
  -- Private helper keeps the rule match and its write in the same SQL statement.
  PROCEDURE merge_matches(p_ids IN nw_approach_ids, p_changed OUT PLS_INTEGER) IS
  BEGIN
    MERGE INTO alert a
    USING (
      SELECT id, severity
      FROM (
        SELECT c.id, r.severity,
               ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY r.priority) AS rule_order
        FROM close_approach c
        JOIN risk_rule r ON c.distance_au <= r.max_au
        WHERE c.id IN (SELECT COLUMN_VALUE FROM TABLE(p_ids))
      )
      WHERE rule_order = 1
    ) s
    ON (a.approach_id = s.id)
    WHEN MATCHED THEN UPDATE SET a.severity = s.severity WHERE a.severity <> s.severity
    WHEN NOT MATCHED THEN INSERT (approach_id, severity) VALUES (s.id, s.severity);
    p_changed := SQL%ROWCOUNT;
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      RAISE_APPLICATION_ERROR(-20104, 'Another transaction refreshed this alert. Retry the operation.', TRUE);
  END merge_matches;

  PROCEDURE sync_ids(p_ids IN nw_approach_ids, p_changed OUT PLS_INTEGER) IS
  BEGIN
    p_changed := 0;
    IF p_ids.COUNT > 0 THEN
      merge_matches(p_ids, p_changed);
    END IF;
  EXCEPTION
    WHEN COLLECTION_IS_NULL THEN
      RAISE_APPLICATION_ERROR(-20105, 'Pass an initialized collection of approach IDs.');
  END sync_ids;

  PROCEDURE refresh_all(p_batch_size IN PLS_INTEGER, p_changed OUT PLS_INTEGER) IS
    CURSOR c_approaches IS SELECT id FROM close_approach ORDER BY id;
    l_ids nw_approach_ids;
    l_changed PLS_INTEGER;
    e_bad_batch EXCEPTION;
  BEGIN
    SAVEPOINT nw_refresh;
    IF p_batch_size IS NULL OR p_batch_size NOT BETWEEN 1 AND 5000 THEN
      RAISE e_bad_batch;
    END IF;
    p_changed := 0;
    OPEN c_approaches;
    LOOP
      FETCH c_approaches BULK COLLECT INTO l_ids LIMIT p_batch_size;
      EXIT WHEN l_ids.COUNT = 0;
      merge_matches(l_ids, l_changed);
      p_changed := p_changed + l_changed;
    END LOOP;
    CLOSE c_approaches;
  EXCEPTION
    WHEN e_bad_batch THEN
      RAISE_APPLICATION_ERROR(-20106, 'Batch size must be between 1 and 5,000.');
    WHEN OTHERS THEN
      IF c_approaches%ISOPEN THEN CLOSE c_approaches; END IF;
      ROLLBACK TO nw_refresh;
      RAISE;
  END refresh_all;
END night_watch_pkg;
/

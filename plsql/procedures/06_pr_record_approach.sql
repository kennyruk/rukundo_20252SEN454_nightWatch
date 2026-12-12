-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PROCEDURE pr_record_approach (
  p_id IN OUT close_approach.id%TYPE,
  p_designation IN close_approach.designation%TYPE,
  p_utc IN close_approach.approach_utc%TYPE,
  p_distance IN close_approach.distance_au%TYPE,
  p_severity OUT risk_rule.severity%TYPE
) AUTHID DEFINER IS
  l_changed PLS_INTEGER;
  e_invalid_input EXCEPTION;
BEGIN
  SAVEPOINT nw_record;
  IF TRIM(p_id) IS NULL OR TRIM(p_designation) IS NULL OR p_utc IS NULL
      OR LENGTH(TRIM(p_id)) > 110 OR LENGTH(TRIM(p_designation)) > 64
      OR p_distance IS NULL OR p_distance < 0 THEN
    RAISE e_invalid_input;
  END IF;
  p_id := TRIM(p_id);
  BEGIN
    INSERT INTO asteroid (designation)
    SELECT TRIM(p_designation) FROM dual
    WHERE NOT EXISTS (SELECT 1 FROM asteroid WHERE designation = TRIM(p_designation));
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN NULL; -- The same designation was inserted concurrently.
  END;
  INSERT INTO close_approach (id, designation, approach_utc, distance_au)
  VALUES (p_id, TRIM(p_designation), p_utc, p_distance);
  p_severity := fn_severity(p_distance);
  -- Also runs before the Phase VI automatic trigger is installed.
  IF p_severity IS NOT NULL THEN
    SELECT COUNT(*) INTO l_changed FROM alert WHERE approach_id = p_id;
    IF l_changed = 0 THEN
      night_watch_pkg.sync_ids(nw_approach_ids(p_id), l_changed);
    END IF;
  END IF;
EXCEPTION
  WHEN e_invalid_input THEN
    ROLLBACK TO nw_record;
    RAISE_APPLICATION_ERROR(-20107, 'Supply an ID, asteroid designation, UTC time and nonnegative distance.');
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO nw_record;
    RAISE_APPLICATION_ERROR(-20108, 'That approach ID already exists.');
  WHEN OTHERS THEN
    ROLLBACK TO nw_record;
    RAISE;
END;
/

-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE FUNCTION fn_severity (
  p_au IN close_approach.distance_au%TYPE
) RETURN VARCHAR2 AUTHID DEFINER IS
  l_severity risk_rule.severity%TYPE;
  e_negative_distance EXCEPTION;
BEGIN
  IF p_au < 0 THEN RAISE e_negative_distance; END IF;
  SELECT severity INTO l_severity
  FROM risk_rule
  WHERE p_au <= max_au
  ORDER BY priority
  FETCH FIRST 1 ROW ONLY;
  RETURN l_severity;
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN NULL;
  WHEN e_negative_distance THEN
    RAISE_APPLICATION_ERROR(-20101, 'Distance in AU must be zero or greater.');
END;
/

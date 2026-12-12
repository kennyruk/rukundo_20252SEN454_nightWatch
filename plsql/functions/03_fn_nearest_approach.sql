-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE FUNCTION fn_nearest_approach (
  p_designation IN asteroid.designation%TYPE
) RETURN VARCHAR2 AUTHID DEFINER IS
  l_id close_approach.id%TYPE;
  e_designation_required EXCEPTION;
BEGIN
  IF TRIM(p_designation) IS NULL THEN RAISE e_designation_required; END IF;
  SELECT id INTO l_id FROM close_approach
  WHERE designation = TRIM(p_designation) AND distance_au IS NOT NULL
  ORDER BY distance_au, id
  FETCH FIRST 1 ROW ONLY;
  RETURN l_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN NULL;
  WHEN e_designation_required THEN
    RAISE_APPLICATION_ERROR(-20103, 'Supply an asteroid designation.');
END;
/

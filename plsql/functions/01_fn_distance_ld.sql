-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE FUNCTION fn_distance_ld (
  p_au IN close_approach.distance_au%TYPE
) RETURN NUMBER AUTHID DEFINER IS
  c_km_per_au CONSTANT NUMBER := 149597870.7;
  c_mean_moon_km CONSTANT NUMBER := 384400;
  e_negative_distance EXCEPTION;
BEGIN
  IF p_au < 0 THEN RAISE e_negative_distance; END IF;
  RETURN p_au * (c_km_per_au / c_mean_moon_km);
EXCEPTION
  WHEN e_negative_distance THEN
    RAISE_APPLICATION_ERROR(-20101, 'Distance in AU must be zero or greater.');
  WHEN VALUE_ERROR THEN
    RAISE_APPLICATION_ERROR(-20102, 'Distance is outside the supported numeric range.');
END;
/

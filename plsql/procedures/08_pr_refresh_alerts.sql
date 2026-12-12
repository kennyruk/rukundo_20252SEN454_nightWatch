-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PROCEDURE pr_refresh_alerts (
  p_batch_size IN PLS_INTEGER,
  p_changed OUT PLS_INTEGER
) AUTHID DEFINER IS
BEGIN
  night_watch_pkg.refresh_all(p_batch_size, p_changed);
EXCEPTION
  WHEN VALUE_ERROR THEN
    RAISE_APPLICATION_ERROR(-20111, 'The alert refresh received an invalid batch value.', TRUE);
END;
/

-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PROCEDURE pr_acknowledge_alert (
  p_id IN alert.alert_id%TYPE,
  p_status OUT alert.status%TYPE
) AUTHID DEFINER IS
  e_id_required EXCEPTION;
BEGIN
  IF p_id IS NULL OR p_id < 1 OR p_id <> TRUNC(p_id) THEN RAISE e_id_required; END IF;
  UPDATE alert SET status = 'ACKNOWLEDGED'
  WHERE alert_id = p_id AND status = 'OPEN'
  RETURNING status INTO p_status;
  IF SQL%ROWCOUNT = 0 THEN
    SELECT status INTO p_status FROM alert WHERE alert_id = p_id;
  END IF;
EXCEPTION
  WHEN e_id_required THEN
    RAISE_APPLICATION_ERROR(-20109, 'Supply a positive whole alert ID.');
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20110, 'Alert ID was not found.');
END;
/

-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Scheduler entry point. Use a separate session because this routine owns the transaction.
CREATE OR REPLACE PROCEDURE pr_nightly_monitor AUTHID DEFINER IS
  l_changed PLS_INTEGER := 0;
  l_pending PLS_INTEGER;
  l_reason VARCHAR2(200);
BEGIN
  l_reason := nw_policy.denied_reason(nw_policy.effective_date());
  SELECT COUNT(*) INTO l_pending FROM (
    SELECT c.id, MIN(r.severity) KEEP (DENSE_RANK FIRST ORDER BY r.priority) AS expected
    FROM close_approach c JOIN risk_rule r ON r.max_au >= c.distance_au
    GROUP BY c.id
  ) expected_rows LEFT JOIN alert a ON a.approach_id=expected_rows.id
  WHERE a.alert_id IS NULL OR a.severity <> expected_rows.expected;
  IF l_reason IS NULL AND l_pending > 0 THEN
    pr_refresh_alerts(500,l_changed);
    COMMIT;
  END IF;
  DBMS_OUTPUT.PUT_LINE('Pending='||l_pending||', changed='||l_changed||
                       ', mode='||COALESCE(l_reason||CASE WHEN l_reason IS NOT NULL THEN ' / read only' END,'refresh permitted'));
EXCEPTION
  WHEN OTHERS THEN ROLLBACK; RAISE;
END;
/

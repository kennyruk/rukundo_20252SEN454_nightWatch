-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
PROMPT Join and reporting view
SELECT id, designation, object_name, approach_utc, distance_au, orbit_class
FROM vw_approach_report ORDER BY distance_au NULLS LAST, id FETCH FIRST 10 ROWS ONLY;

PROMPT GROUP BY and summary view
SELECT * FROM vw_approach_monthly ORDER BY approach_month DESC FETCH FIRST 10 ROWS ONLY;

PROMPT Subquery and protected view
SELECT alert_id, approach_id, severity, status
FROM vw_open_alerts
WHERE approach_id IN (SELECT id FROM close_approach WHERE distance_au <= 0.002)
ORDER BY alert_id FETCH FIRST 10 ROWS ONLY;

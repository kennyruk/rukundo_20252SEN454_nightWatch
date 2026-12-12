-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE VIEW vw_approach_report AS
SELECT a.id, a.designation, COALESCE(c.full_name, a.full_name) AS object_name,
       a.approach_utc, a.distance_au, a.velocity_km_s, c.neo, c.pha,
       p.diameter AS catalogue_diameter_km, a.diameter_km AS approach_diameter_km, o.class AS orbit_class
FROM close_approach a
JOIN asteroid s ON s.designation = a.designation
LEFT JOIN catalogue_object c ON c.designation = s.designation
LEFT JOIN physical_properties p ON p.designation = s.designation
LEFT JOIN orbit_solution o ON o.designation = s.designation;

CREATE OR REPLACE VIEW vw_approach_monthly AS
SELECT TRUNC(CAST(approach_utc AS DATE), 'MM') AS approach_month,
       COUNT(*) AS encounter_count, MIN(distance_au) AS nearest_au
FROM close_approach
WHERE approach_utc IS NOT NULL
GROUP BY TRUNC(CAST(approach_utc AS DATE), 'MM');

CREATE OR REPLACE VIEW vw_open_alerts AS
SELECT a.alert_id, a.approach_id, a.severity, a.status, a.created_at
FROM alert a JOIN close_approach c ON c.id = a.approach_id
JOIN risk_rule r ON r.severity = a.severity
WHERE a.status = 'OPEN' AND c.distance_au <= r.max_au
WITH READ ONLY CONSTRAINT ck_vw_open_alerts_readonly;

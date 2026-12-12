-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Restrict the browser to selected columns and the two workflow procedures.
CREATE OR REPLACE VIEW vw_nw_encounters AS
SELECT c.id, c.designation, c.object_name, c.approach_utc, c.distance_au,
       ROUND(fn_distance_ld(c.distance_au),5) AS distance_ld, c.velocity_km_s,
       c.orbit_class, c.pha, c.catalogue_diameter_km, c.approach_diameter_km,
       a.alert_id, a.severity, a.status
FROM vw_approach_report c
LEFT JOIN (SELECT a.alert_id,a.approach_id,a.severity,a.status,r.max_au
           FROM alert a JOIN risk_rule r ON r.severity=a.severity) a
  ON a.approach_id=c.id AND c.distance_au <= a.max_au
WITH READ ONLY CONSTRAINT ck_vw_nw_encounters_readonly;

CREATE OR REPLACE VIEW vw_nw_audit AS
SELECT audit_id, database_user, attempted_at, effective_date, table_name, operation, result, reason
FROM audit_log
WITH READ ONLY CONSTRAINT ck_vw_nw_audit_readonly;

CREATE OR REPLACE VIEW vw_nw_health AS
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS operator_name,
       TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'Africa/Kigali','YYYY-MM-DD HH24:MI:SS') AS kigali_time,
       nw_policy.denied_reason(nw_policy.effective_date()) AS restriction,
       (SELECT COUNT(*) FROM asteroid) AS asteroid_count,
       (SELECT max_au FROM risk_rule WHERE severity='HIGH') AS high_au,
       (SELECT max_au FROM risk_rule WHERE severity='WATCH') AS watch_au
FROM dual WITH READ ONLY CONSTRAINT ck_vw_nw_health_readonly;
GRANT SELECT ON vw_nw_encounters TO nw_employee;
GRANT SELECT ON vw_nw_audit TO nw_employee;
GRANT SELECT ON vw_nw_health TO nw_employee;

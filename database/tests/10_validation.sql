-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYSTIMESTAMP AS captured_at FROM dual;
SELECT table_name, constraint_name, constraint_type, status, validated
FROM user_constraints ORDER BY table_name, constraint_name;
SELECT 'CATALOGUE RAW' AS metric, COUNT(*) AS row_count FROM stg_catalogue
UNION ALL SELECT 'CATALOGUE CLEAN', COUNT(*) FROM vw_clean_catalogue
UNION ALL SELECT 'CATALOGUE OBJECT', COUNT(*) FROM catalogue_object
UNION ALL SELECT 'PHYSICAL PROPERTIES', COUNT(*) FROM physical_properties
UNION ALL SELECT 'ORBIT SOLUTION', COUNT(*) FROM orbit_solution
UNION ALL SELECT 'ASTEROID', COUNT(*) FROM asteroid
UNION ALL SELECT 'APPROACH RAW', COUNT(*) FROM stg_approach
UNION ALL SELECT 'APPROACH CLEAN', COUNT(*) FROM vw_clean_approach
UNION ALL SELECT 'CLOSE APPROACH', COUNT(*) FROM close_approach
UNION ALL SELECT 'APPROACHES WITHOUT CATALOGUE', COUNT(*)
  FROM close_approach a WHERE NOT EXISTS (SELECT 1 FROM catalogue_object c WHERE c.designation = a.designation);

DECLARE
  l_errors NUMBER;
BEGIN
  SELECT
    ABS((SELECT COUNT(*) FROM vw_clean_catalogue) - (SELECT COUNT(*) FROM catalogue_object)) +
    ABS((SELECT COUNT(*) FROM vw_clean_catalogue) - (SELECT COUNT(*) FROM orbit_solution)) +
    ABS((SELECT COUNT(*) FROM vw_clean_catalogue) - (SELECT COUNT(*) FROM physical_properties)) +
    ABS((SELECT COUNT(*) FROM stg_approach) - 7747) +
    ABS((SELECT COUNT(*) FROM stg_catalogue) - 22895) +
    ABS((SELECT COUNT(*) FROM vw_clean_approach) - 7747) +
    ABS((SELECT COUNT(*) FROM vw_clean_catalogue) - 22895) +
    (SELECT COUNT(*) FROM vw_clean_approach v WHERE NOT EXISTS (SELECT 1 FROM close_approach c
       WHERE c.id = v.id AND c.designation = v.designation AND c.approach_utc = v.approach_utc
         AND c.distance_au = v.distance_au)) +
    (SELECT COUNT(*) FROM vw_clean_catalogue v WHERE NOT EXISTS (SELECT 1 FROM catalogue_object c
       WHERE c.designation = v.pdes AND c.id = v.id)) +
    (SELECT COUNT(*) FROM user_constraints WHERE constraint_type IN ('P','R','U','C') AND (status <> 'ENABLED' OR validated <> 'VALIDATED')) +
    (SELECT COUNT(*) FROM close_approach a WHERE NOT EXISTS (SELECT 1 FROM asteroid b WHERE b.designation = a.designation)) +
    (SELECT COUNT(*) FROM catalogue_object c WHERE NOT EXISTS (SELECT 1 FROM asteroid b WHERE b.designation = c.designation)) +
    (SELECT COUNT(*) FROM orbit_solution o WHERE NOT EXISTS (SELECT 1 FROM asteroid b WHERE b.designation = o.designation)) +
    (SELECT COUNT(*) FROM physical_properties p WHERE NOT EXISTS (SELECT 1 FROM asteroid b WHERE b.designation = p.designation)) +
    (SELECT COUNT(*) FROM alert a WHERE a.approach_id IS NOT NULL AND NOT EXISTS
       (SELECT 1 FROM close_approach c WHERE c.id = a.approach_id)) +
    (SELECT COUNT(*) FROM alert a WHERE NOT EXISTS (SELECT 1 FROM risk_rule r WHERE r.severity = a.severity))
  INTO l_errors FROM dual;
  IF l_errors <> 0 THEN RAISE_APPLICATION_ERROR(-20900, 'Load reconciliation, constraints or orphan check failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: source rows accounted for (additional operator records allowed), enabled and validated constraints, and zero orphans');
END;
/

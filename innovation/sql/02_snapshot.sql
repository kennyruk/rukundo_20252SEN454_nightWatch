-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Each row fits on a single line. SQL*Plus sends the JSON lines to the local Python process.
SET TRANSACTION READ ONLY;
SELECT JSON_OBJECT('type' VALUE 'health','pdb' VALUE pdb_name,'operator' VALUE operator_name,
 'time' VALUE kigali_time,'restriction' VALUE restriction,'objects' VALUE asteroid_count,
 'high' VALUE high_au,'watch' VALUE watch_au) FROM kenny_admin.vw_nw_health;
SELECT JSON_OBJECT('type' VALUE 'event','id' VALUE id,'des' VALUE designation,'name' VALUE object_name,
 'utc' VALUE TO_CHAR(approach_utc,'YYYY-MM-DD"T"HH24:MI:SS'),'au' VALUE distance_au,
 'ld' VALUE distance_ld,'speed' VALUE velocity_km_s,'orbit' VALUE orbit_class,'pha' VALUE pha,
 'diam' VALUE COALESCE(catalogue_diameter_km,approach_diameter_km),'aid' VALUE alert_id,
 'level' VALUE severity,'state' VALUE status)
FROM kenny_admin.vw_nw_encounters ORDER BY distance_au NULLS LAST,id;
SELECT JSON_OBJECT('type' VALUE 'audit','id' VALUE audit_id,'user' VALUE database_user,
 'time' VALUE TO_CHAR(attempted_at AT TIME ZONE 'Africa/Kigali','YYYY-MM-DD HH24:MI:SS'),
 'date' VALUE TO_CHAR(effective_date,'YYYY-MM-DD'),'table' VALUE table_name,
 'op' VALUE operation,'result' VALUE result,'reason' VALUE reason)
FROM kenny_admin.vw_nw_audit ORDER BY audit_id DESC FETCH FIRST 100 ROWS ONLY;
ROLLBACK;

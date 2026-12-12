-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

CREATE OR REPLACE VIEW vw_norm_catalogue AS
SELECT
    TRIM(id) AS id,
    TRIM(spkid) AS spkid,
    TRIM(full_name) AS full_name,
    TRIM(pdes) AS pdes,
    TRIM(name) AS name,
    TRIM(prefix) AS prefix,
    CASE UPPER(TRIM(neo)) WHEN 'YES' THEN 'Y' WHEN 'NO' THEN 'N' ELSE UPPER(TRIM(neo)) END AS neo,
    CASE UPPER(TRIM(pha)) WHEN 'YES' THEN 'Y' WHEN 'NO' THEN 'N' ELSE UPPER(TRIM(pha)) END AS pha,
    TRIM(h) AS h,
    TRIM(diameter) AS diameter,
    TRIM(albedo) AS albedo,
    TRIM(diameter_sigma) AS diameter_sigma,
    TRIM(orbit_id) AS orbit_id,
    TRIM(epoch) AS epoch,
    TRIM(epoch_mjd) AS epoch_mjd,
    TRIM(epoch_cal) AS epoch_cal,
    UPPER(TRIM(equinox)) AS equinox,
    TRIM(e) AS e,
    TRIM(a) AS a,
    TRIM(q) AS q,
    TRIM(i) AS i,
    TRIM(om) AS om,
    TRIM(w) AS w,
    TRIM(ma) AS ma,
    TRIM(ad) AS ad,
    TRIM(n) AS n,
    TRIM(tp) AS tp,
    TRIM(tp_cal) AS tp_cal,
    TRIM(per) AS per,
    TRIM(per_y) AS per_y,
    TRIM(moid) AS moid,
    TRIM(moid_ld) AS moid_ld,
    TRIM(sigma_e) AS sigma_e,
    TRIM(sigma_a) AS sigma_a,
    TRIM(sigma_q) AS sigma_q,
    TRIM(sigma_i) AS sigma_i,
    TRIM(sigma_om) AS sigma_om,
    TRIM(sigma_w) AS sigma_w,
    TRIM(sigma_ma) AS sigma_ma,
    TRIM(sigma_ad) AS sigma_ad,
    TRIM(sigma_n) AS sigma_n,
    TRIM(sigma_tp) AS sigma_tp,
    TRIM(sigma_per) AS sigma_per,
    UPPER(TRIM(class)) AS class,
    TRIM(rms) AS rms
FROM stg_catalogue;

CREATE OR REPLACE VIEW vw_clean_catalogue AS
SELECT
    id AS id,
    spkid AS spkid,
    full_name AS full_name,
    pdes AS pdes,
    name AS name,
    prefix AS prefix,
    neo AS neo,
    pha AS pha,
    TO_NUMBER(h DEFAULT NULL ON CONVERSION ERROR) AS h,
    TO_NUMBER(diameter DEFAULT NULL ON CONVERSION ERROR) AS diameter,
    TO_NUMBER(albedo DEFAULT NULL ON CONVERSION ERROR) AS albedo,
    TO_NUMBER(diameter_sigma DEFAULT NULL ON CONVERSION ERROR) AS diameter_sigma,
    orbit_id AS orbit_id,
    TO_NUMBER(epoch DEFAULT NULL ON CONVERSION ERROR) AS epoch,
    TO_NUMBER(epoch_mjd DEFAULT NULL ON CONVERSION ERROR) AS epoch_mjd,
    TO_NUMBER(epoch_cal DEFAULT NULL ON CONVERSION ERROR) AS epoch_cal,
    equinox AS equinox,
    TO_NUMBER(e DEFAULT NULL ON CONVERSION ERROR) AS e,
    TO_NUMBER(a DEFAULT NULL ON CONVERSION ERROR) AS a,
    TO_NUMBER(q DEFAULT NULL ON CONVERSION ERROR) AS q,
    TO_NUMBER(i DEFAULT NULL ON CONVERSION ERROR) AS i,
    TO_NUMBER(om DEFAULT NULL ON CONVERSION ERROR) AS om,
    TO_NUMBER(w DEFAULT NULL ON CONVERSION ERROR) AS w,
    TO_NUMBER(ma DEFAULT NULL ON CONVERSION ERROR) AS ma,
    TO_NUMBER(ad DEFAULT NULL ON CONVERSION ERROR) AS ad,
    TO_NUMBER(n DEFAULT NULL ON CONVERSION ERROR) AS n,
    TO_NUMBER(tp DEFAULT NULL ON CONVERSION ERROR) AS tp,
    TO_NUMBER(tp_cal DEFAULT NULL ON CONVERSION ERROR) AS tp_cal,
    TO_NUMBER(per DEFAULT NULL ON CONVERSION ERROR) AS per,
    TO_NUMBER(per_y DEFAULT NULL ON CONVERSION ERROR) AS per_y,
    TO_NUMBER(moid DEFAULT NULL ON CONVERSION ERROR) AS moid,
    TO_NUMBER(moid_ld DEFAULT NULL ON CONVERSION ERROR) AS moid_ld,
    TO_NUMBER(sigma_e DEFAULT NULL ON CONVERSION ERROR) AS sigma_e,
    TO_NUMBER(sigma_a DEFAULT NULL ON CONVERSION ERROR) AS sigma_a,
    TO_NUMBER(sigma_q DEFAULT NULL ON CONVERSION ERROR) AS sigma_q,
    TO_NUMBER(sigma_i DEFAULT NULL ON CONVERSION ERROR) AS sigma_i,
    TO_NUMBER(sigma_om DEFAULT NULL ON CONVERSION ERROR) AS sigma_om,
    TO_NUMBER(sigma_w DEFAULT NULL ON CONVERSION ERROR) AS sigma_w,
    TO_NUMBER(sigma_ma DEFAULT NULL ON CONVERSION ERROR) AS sigma_ma,
    TO_NUMBER(sigma_ad DEFAULT NULL ON CONVERSION ERROR) AS sigma_ad,
    TO_NUMBER(sigma_n DEFAULT NULL ON CONVERSION ERROR) AS sigma_n,
    TO_NUMBER(sigma_tp DEFAULT NULL ON CONVERSION ERROR) AS sigma_tp,
    TO_NUMBER(sigma_per DEFAULT NULL ON CONVERSION ERROR) AS sigma_per,
    class AS class,
    TO_NUMBER(rms DEFAULT NULL ON CONVERSION ERROR) AS rms
FROM (
    SELECT n.*, ROW_NUMBER() OVER (PARTITION BY pdes ORDER BY id, full_name NULLS LAST) AS rn
    FROM vw_norm_catalogue n
    WHERE 1=1 AND id IS NOT NULL AND pdes IS NOT NULL
)
WHERE rn = 1;

PROMPT CATALOGUE cleaning counts
SELECT COUNT(*) AS raw_rows,
       SUM(CASE WHEN DECODE(id, TRIM(id), 0, 1) = 1 OR
           DECODE(spkid, TRIM(spkid), 0, 1) = 1 OR
           DECODE(full_name, TRIM(full_name), 0, 1) = 1 OR
           DECODE(pdes, TRIM(pdes), 0, 1) = 1 OR
           DECODE(name, TRIM(name), 0, 1) = 1 OR
           DECODE(prefix, TRIM(prefix), 0, 1) = 1 OR
           DECODE(neo, TRIM(neo), 0, 1) = 1 OR
           DECODE(pha, TRIM(pha), 0, 1) = 1 OR
           DECODE(h, TRIM(h), 0, 1) = 1 OR
           DECODE(diameter, TRIM(diameter), 0, 1) = 1 OR
           DECODE(albedo, TRIM(albedo), 0, 1) = 1 OR
           DECODE(diameter_sigma, TRIM(diameter_sigma), 0, 1) = 1 OR
           DECODE(orbit_id, TRIM(orbit_id), 0, 1) = 1 OR
           DECODE(epoch, TRIM(epoch), 0, 1) = 1 OR
           DECODE(epoch_mjd, TRIM(epoch_mjd), 0, 1) = 1 OR
           DECODE(epoch_cal, TRIM(epoch_cal), 0, 1) = 1 OR
           DECODE(equinox, TRIM(equinox), 0, 1) = 1 OR
           DECODE(e, TRIM(e), 0, 1) = 1 OR
           DECODE(a, TRIM(a), 0, 1) = 1 OR
           DECODE(q, TRIM(q), 0, 1) = 1 OR
           DECODE(i, TRIM(i), 0, 1) = 1 OR
           DECODE(om, TRIM(om), 0, 1) = 1 OR
           DECODE(w, TRIM(w), 0, 1) = 1 OR
           DECODE(ma, TRIM(ma), 0, 1) = 1 OR
           DECODE(ad, TRIM(ad), 0, 1) = 1 OR
           DECODE(n, TRIM(n), 0, 1) = 1 OR
           DECODE(tp, TRIM(tp), 0, 1) = 1 OR
           DECODE(tp_cal, TRIM(tp_cal), 0, 1) = 1 OR
           DECODE(per, TRIM(per), 0, 1) = 1 OR
           DECODE(per_y, TRIM(per_y), 0, 1) = 1 OR
           DECODE(moid, TRIM(moid), 0, 1) = 1 OR
           DECODE(moid_ld, TRIM(moid_ld), 0, 1) = 1 OR
           DECODE(sigma_e, TRIM(sigma_e), 0, 1) = 1 OR
           DECODE(sigma_a, TRIM(sigma_a), 0, 1) = 1 OR
           DECODE(sigma_q, TRIM(sigma_q), 0, 1) = 1 OR
           DECODE(sigma_i, TRIM(sigma_i), 0, 1) = 1 OR
           DECODE(sigma_om, TRIM(sigma_om), 0, 1) = 1 OR
           DECODE(sigma_w, TRIM(sigma_w), 0, 1) = 1 OR
           DECODE(sigma_ma, TRIM(sigma_ma), 0, 1) = 1 OR
           DECODE(sigma_ad, TRIM(sigma_ad), 0, 1) = 1 OR
           DECODE(sigma_n, TRIM(sigma_n), 0, 1) = 1 OR
           DECODE(sigma_tp, TRIM(sigma_tp), 0, 1) = 1 OR
           DECODE(sigma_per, TRIM(sigma_per), 0, 1) = 1 OR
           DECODE(class, TRIM(class), 0, 1) = 1 OR
           DECODE(rms, TRIM(rms), 0, 1) = 1 THEN 1 ELSE 0 END) AS rows_trimmed,
       SUM(CASE WHEN DECODE(TRIM(neo), CASE UPPER(TRIM(neo)) WHEN 'YES' THEN 'Y' WHEN 'NO' THEN 'N' ELSE UPPER(TRIM(neo)) END, 0, 1) = 1 OR DECODE(TRIM(pha), CASE UPPER(TRIM(pha)) WHEN 'YES' THEN 'Y' WHEN 'NO' THEN 'N' ELSE UPPER(TRIM(pha)) END, 0, 1) = 1 OR DECODE(TRIM(equinox), UPPER(TRIM(equinox)), 0, 1) = 1 OR DECODE(TRIM(class), UPPER(TRIM(class)), 0, 1) = 1 THEN 1 ELSE 0 END) AS rows_canonicalized,
       SUM(CASE WHEN TRIM(h) IS NOT NULL OR TRIM(epoch) IS NOT NULL OR TRIM(diameter) IS NOT NULL THEN 1 ELSE 0 END) AS rows_numeric
FROM stg_catalogue;

SELECT (SELECT COUNT(*) FROM vw_norm_catalogue WHERE NOT (pdes IS NOT NULL AND id IS NOT NULL)) AS missing_keys,
       (SELECT COUNT(*) FROM vw_norm_catalogue WHERE pdes IS NOT NULL AND id IS NOT NULL)
       - (SELECT COUNT(*) FROM vw_clean_catalogue) AS duplicate_keys_removed,
       (SELECT COUNT(*) FROM vw_clean_catalogue) AS clean_rows
FROM dual;

DECLARE
  l_invalid NUMBER;
BEGIN
  SELECT SUM(CASE WHEN LENGTH(id) > 80 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(spkid) > 50 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(full_name) > 260 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(pdes) > 64 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(name) > 160 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(prefix) > 12 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN neo NOT IN ('Y', 'N') THEN 1 ELSE 0 END)
    + SUM(CASE WHEN pha NOT IN ('Y', 'N') THEN 1 ELSE 0 END)
    + SUM(CASE WHEN h IS NOT NULL AND TO_NUMBER(h DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN diameter IS NOT NULL AND TO_NUMBER(diameter DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN albedo IS NOT NULL AND TO_NUMBER(albedo DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN diameter_sigma IS NOT NULL AND TO_NUMBER(diameter_sigma DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(orbit_id) > 80 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN epoch IS NOT NULL AND TO_NUMBER(epoch DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN epoch_mjd IS NOT NULL AND TO_NUMBER(epoch_mjd DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN epoch_cal IS NOT NULL AND TO_NUMBER(epoch_cal DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(equinox) > 20 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN e IS NOT NULL AND TO_NUMBER(e DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN a IS NOT NULL AND TO_NUMBER(a DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN q IS NOT NULL AND TO_NUMBER(q DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN i IS NOT NULL AND TO_NUMBER(i DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN om IS NOT NULL AND TO_NUMBER(om DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN w IS NOT NULL AND TO_NUMBER(w DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN ma IS NOT NULL AND TO_NUMBER(ma DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN ad IS NOT NULL AND TO_NUMBER(ad DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN n IS NOT NULL AND TO_NUMBER(n DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN tp IS NOT NULL AND TO_NUMBER(tp DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN tp_cal IS NOT NULL AND TO_NUMBER(tp_cal DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN per IS NOT NULL AND TO_NUMBER(per DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN per_y IS NOT NULL AND TO_NUMBER(per_y DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN moid IS NOT NULL AND TO_NUMBER(moid DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN moid_ld IS NOT NULL AND TO_NUMBER(moid_ld DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_e IS NOT NULL AND TO_NUMBER(sigma_e DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_a IS NOT NULL AND TO_NUMBER(sigma_a DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_q IS NOT NULL AND TO_NUMBER(sigma_q DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_i IS NOT NULL AND TO_NUMBER(sigma_i DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_om IS NOT NULL AND TO_NUMBER(sigma_om DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_w IS NOT NULL AND TO_NUMBER(sigma_w DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_ma IS NOT NULL AND TO_NUMBER(sigma_ma DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_ad IS NOT NULL AND TO_NUMBER(sigma_ad DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_n IS NOT NULL AND TO_NUMBER(sigma_n DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_tp IS NOT NULL AND TO_NUMBER(sigma_tp DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN sigma_per IS NOT NULL AND TO_NUMBER(sigma_per DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(class) > 20 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN rms IS NOT NULL AND TO_NUMBER(rms DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
  INTO l_invalid
  FROM vw_norm_catalogue;
  DBMS_OUTPUT.PUT_LINE('catalogue: invalid numeric, date, flag or width cells = ' || NVL(l_invalid,0));
  IF NVL(l_invalid,0) > 0 THEN
    RAISE_APPLICATION_ERROR(-20011, 'catalogue: review invalid source cells in VW_NORM_CATALOGUE');
  END IF;
END;
/

CREATE OR REPLACE VIEW vw_norm_approach AS
SELECT
    TRIM(id) AS id,
    TRIM(designation) AS designation,
    TRIM(full_name) AS full_name,
    TRIM(src_date) AS src_date,
    TRIM(distance_au) AS distance_au,
    TRIM(distance_ld) AS distance_ld,
    TRIM(distance_km) AS distance_km,
    TRIM(distance_min_au) AS distance_min_au,
    TRIM(distance_max_au) AS distance_max_au,
    TRIM(velocity_km_s) AS velocity_km_s,
    TRIM(abs_magnitude_h) AS abs_magnitude_h,
    TRIM(diameter_km) AS diameter_km,
    TRIM(time_uncertainty) AS time_uncertainty,
    TRIM(url) AS url
FROM stg_approach;

CREATE OR REPLACE VIEW vw_clean_approach AS
SELECT
    id AS id,
    designation AS designation,
    full_name AS full_name,
    TO_TIMESTAMP(src_date DEFAULT NULL ON CONVERSION ERROR, 'FXYYYY-MM-DD"T"HH24:MI:SS"Z"') AS approach_utc,
    TO_NUMBER(distance_au DEFAULT NULL ON CONVERSION ERROR) AS distance_au,
    TO_NUMBER(distance_ld DEFAULT NULL ON CONVERSION ERROR) AS distance_ld,
    TO_NUMBER(distance_km DEFAULT NULL ON CONVERSION ERROR) AS distance_km,
    TO_NUMBER(distance_min_au DEFAULT NULL ON CONVERSION ERROR) AS distance_min_au,
    TO_NUMBER(distance_max_au DEFAULT NULL ON CONVERSION ERROR) AS distance_max_au,
    TO_NUMBER(velocity_km_s DEFAULT NULL ON CONVERSION ERROR) AS velocity_km_s,
    TO_NUMBER(abs_magnitude_h DEFAULT NULL ON CONVERSION ERROR) AS abs_magnitude_h,
    TO_NUMBER(diameter_km DEFAULT NULL ON CONVERSION ERROR) AS diameter_km,
    time_uncertainty AS time_uncertainty,
    url AS url
FROM (
    SELECT n.*, ROW_NUMBER() OVER (PARTITION BY id ORDER BY id, full_name NULLS LAST) AS rn
    FROM vw_norm_approach n
    WHERE 1=1 AND designation IS NOT NULL AND id IS NOT NULL
)
WHERE rn = 1;

PROMPT APPROACH cleaning counts
SELECT COUNT(*) AS raw_rows,
       SUM(CASE WHEN DECODE(id, TRIM(id), 0, 1) = 1 OR
           DECODE(designation, TRIM(designation), 0, 1) = 1 OR
           DECODE(full_name, TRIM(full_name), 0, 1) = 1 OR
           DECODE(src_date, TRIM(src_date), 0, 1) = 1 OR
           DECODE(distance_au, TRIM(distance_au), 0, 1) = 1 OR
           DECODE(distance_ld, TRIM(distance_ld), 0, 1) = 1 OR
           DECODE(distance_km, TRIM(distance_km), 0, 1) = 1 OR
           DECODE(distance_min_au, TRIM(distance_min_au), 0, 1) = 1 OR
           DECODE(distance_max_au, TRIM(distance_max_au), 0, 1) = 1 OR
           DECODE(velocity_km_s, TRIM(velocity_km_s), 0, 1) = 1 OR
           DECODE(abs_magnitude_h, TRIM(abs_magnitude_h), 0, 1) = 1 OR
           DECODE(diameter_km, TRIM(diameter_km), 0, 1) = 1 OR
           DECODE(time_uncertainty, TRIM(time_uncertainty), 0, 1) = 1 OR
           DECODE(url, TRIM(url), 0, 1) = 1 THEN 1 ELSE 0 END) AS rows_trimmed,
       0 AS rows_canonicalized, -- preserve designation spellings without an alias crosswalk
       SUM(CASE WHEN TRIM(distance_au) IS NOT NULL OR TRIM(velocity_km_s) IS NOT NULL OR TRIM(abs_magnitude_h) IS NOT NULL OR TRIM(diameter_km) IS NOT NULL THEN 1 ELSE 0 END) AS rows_numeric,
       SUM(CASE WHEN TRIM(src_date) IS NOT NULL THEN 1 ELSE 0 END) AS rows_utc_timestamp
FROM stg_approach;

SELECT (SELECT COUNT(*) FROM vw_norm_approach WHERE NOT (id IS NOT NULL AND designation IS NOT NULL)) AS missing_keys,
       (SELECT COUNT(*) FROM vw_norm_approach WHERE id IS NOT NULL AND designation IS NOT NULL)
       - (SELECT COUNT(*) FROM vw_clean_approach) AS duplicate_keys_removed,
       (SELECT COUNT(*) FROM vw_clean_approach) AS clean_rows
FROM dual;

DECLARE
  l_invalid NUMBER;
BEGIN
  SELECT SUM(CASE WHEN LENGTH(id) > 110 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(designation) > 64 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(full_name) > 260 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN src_date IS NOT NULL AND TO_TIMESTAMP(src_date DEFAULT NULL ON CONVERSION ERROR, 'FXYYYY-MM-DD"T"HH24:MI:SS"Z"') IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN distance_au IS NOT NULL AND TO_NUMBER(distance_au DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN distance_ld IS NOT NULL AND TO_NUMBER(distance_ld DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN distance_km IS NOT NULL AND TO_NUMBER(distance_km DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN distance_min_au IS NOT NULL AND TO_NUMBER(distance_min_au DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN distance_max_au IS NOT NULL AND TO_NUMBER(distance_max_au DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN velocity_km_s IS NOT NULL AND TO_NUMBER(velocity_km_s DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN abs_magnitude_h IS NOT NULL AND TO_NUMBER(abs_magnitude_h DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN diameter_km IS NOT NULL AND TO_NUMBER(diameter_km DEFAULT NULL ON CONVERSION ERROR) IS NULL THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(time_uncertainty) > 100 THEN 1 ELSE 0 END)
    + SUM(CASE WHEN LENGTH(url) > 1000 THEN 1 ELSE 0 END)
  INTO l_invalid
  FROM vw_norm_approach;
  DBMS_OUTPUT.PUT_LINE('approach: invalid numeric, date, flag or width cells = ' || NVL(l_invalid,0));
  IF NVL(l_invalid,0) > 0 THEN
    RAISE_APPLICATION_ERROR(-20011, 'approach: review invalid source cells in VW_NORM_APPROACH');
  END IF;
END;
/

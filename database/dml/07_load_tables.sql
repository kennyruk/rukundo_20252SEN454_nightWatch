-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';
INSERT INTO asteroid (designation)
SELECT pdes FROM vw_clean_catalogue
UNION
SELECT designation FROM vw_clean_approach;

INSERT INTO catalogue_object (designation, id, spkid, full_name, name, prefix, neo, pha)
SELECT pdes, id, spkid, full_name, name, prefix, neo, pha
FROM vw_clean_catalogue;

INSERT INTO physical_properties (designation, h, diameter, albedo, diameter_sigma)
SELECT pdes, h, diameter, albedo, diameter_sigma
FROM vw_clean_catalogue;

INSERT INTO orbit_solution (designation, orbit_id, epoch, epoch_mjd, epoch_cal, equinox, e, a, q, i, om, w, ma, ad, n, tp, tp_cal, per, per_y, moid, moid_ld, sigma_e, sigma_a, sigma_q, sigma_i, sigma_om, sigma_w, sigma_ma, sigma_ad, sigma_n, sigma_tp, sigma_per, class, rms)
SELECT pdes, orbit_id, epoch, epoch_mjd, epoch_cal, equinox, e, a, q, i, om, w, ma, ad, n, tp, tp_cal, per, per_y, moid, moid_ld, sigma_e, sigma_a, sigma_q, sigma_i, sigma_om, sigma_w, sigma_ma, sigma_ad, sigma_n, sigma_tp, sigma_per, class, rms
FROM vw_clean_catalogue;

INSERT INTO close_approach (id, designation, full_name, approach_utc, distance_au, distance_ld, distance_km, distance_min_au, distance_max_au, velocity_km_s, abs_magnitude_h, diameter_km, time_uncertainty, url)
SELECT id, designation, full_name, approach_utc, distance_au, distance_ld, distance_km, distance_min_au, distance_max_au, velocity_km_s, abs_magnitude_h, diameter_km, time_uncertainty, url
FROM vw_clean_approach;

INSERT INTO risk_rule (severity, priority, max_au) VALUES ('HIGH', 1, 0.002);
INSERT INTO risk_rule (severity, priority, max_au) VALUES ('WATCH', 2, 0.005);

-- Validate before publishing any of the typed rows.
@database/tests/10_validation.sql
COMMIT;

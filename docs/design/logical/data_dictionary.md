# Logical data dictionary
Night Watch — Phase II

Single catalogue snapshot; each child references exactly one asteroid. An asteroid may have zero or one catalogue object, physical properties and orbit solution, and zero or many close approaches. Non-key attributes are conservatively optional unless explicitly constrained. Oracle types and sizes are deferred.

## ASTEROID

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| designation | Primary asteroid designation | PK | Yes | Yes |

## CATALOGUE_OBJECT

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| designation | Primary asteroid designation | PK, FK | Yes | Yes |
| id | Source record identifier | UQ | Yes | Yes |
| spkid | JPL SPK identifier | — | No | No |
| full_name | Full name as reported by source | — | No | No |
| name | Object name | — | No | No |
| prefix | Designation prefix | — | No | No |
| neo | Near-Earth object flag | — | No | No |
| pha | Potentially hazardous asteroid flag | — | No | No |

## PHYSICAL_PROPERTIES

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| designation | Primary asteroid designation | PK, FK | Yes | Yes |
| H | Absolute magnitude | — | No | No |
| diameter | Catalogue diameter (km) | — | No | No |
| albedo | Reflectivity | — | No | No |
| diameter_sigma | Diameter uncertainty (km) | — | No | No |

## ORBIT_SOLUTION

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| designation | Primary asteroid designation | PK, FK | Yes | Yes |
| orbit_id | Orbit solution identifier | — | No | No |
| epoch | Epoch Julian date | — | No | No |
| epoch_mjd | Epoch modified Julian date | — | No | No |
| epoch_cal | Epoch calendar representation | — | No | No |
| equinox | Reference equinox | — | No | No |
| e | Eccentricity | — | No | No |
| a | Semimajor axis (AU) | — | No | No |
| q | Perihelion distance (AU) | — | No | No |
| i | Inclination (degrees) | — | No | No |
| om | Ascending node longitude (degrees) | — | No | No |
| w | Argument of perihelion (degrees) | — | No | No |
| ma | Mean anomaly (degrees) | — | No | No |
| ad | Aphelion distance (AU) | — | No | No |
| n | Mean motion (degrees/day) | — | No | No |
| tp | Perihelion passage Julian date | — | No | No |
| tp_cal | Perihelion passage calendar representation | — | No | No |
| per | Orbital period (days) | — | No | No |
| per_y | Orbital period (years) | — | No | No |
| moid | Minimum orbit intersection distance (AU) | — | No | No |
| moid_ld | Minimum orbit intersection distance (lunar distances) | — | No | No |
| sigma_e | Reported uncertainty of Eccentricity | — | No | No |
| sigma_a | Reported uncertainty of Semimajor axis (AU) | — | No | No |
| sigma_q | Reported uncertainty of Perihelion distance (AU) | — | No | No |
| sigma_i | Reported uncertainty of Inclination (degrees) | — | No | No |
| sigma_om | Reported uncertainty of Ascending node longitude (degrees) | — | No | No |
| sigma_w | Reported uncertainty of Argument of perihelion (degrees) | — | No | No |
| sigma_ma | Reported uncertainty of Mean anomaly (degrees) | — | No | No |
| sigma_ad | Reported uncertainty of Aphelion distance (AU) | — | No | No |
| sigma_n | Reported uncertainty of Mean motion (degrees/day) | — | No | No |
| sigma_tp | Reported uncertainty of Perihelion passage Julian date | — | No | No |
| sigma_per | Reported uncertainty of Orbital period (days) | — | No | No |
| class | Orbit classification code | — | No | No |
| rms | Orbit fit root mean square residual | — | No | No |

## CLOSE_APPROACH

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| id | Source record identifier | PK | Yes | Yes |
| designation | Primary asteroid designation | FK | Yes | No |
| full_name | Full name as reported by source | — | No | No |
| date | Approach timestamp UTC | — | No | No |
| distance_au | Nominal approach distance (AU) | — | No | No |
| distance_ld | Nominal approach distance (lunar distances) | — | No | No |
| distance_km | Nominal approach distance (km) | — | No | No |
| distance_min_au | Minimum estimated approach distance (AU) | — | No | No |
| distance_max_au | Maximum estimated approach distance (AU) | — | No | No |
| velocity_km_s | Relative velocity (km/s) | — | No | No |
| abs_magnitude_h | Approach-source absolute magnitude | — | No | No |
| diameter_km | Approach-source diameter (km) | — | No | No |
| time_uncertainty | Reported timing uncertainty | — | No | No |
| url | Source object reference URL | — | No | No |

# Phase II — Normalization
Night Watch | INSY 8311

## Scope
The original CSV and ZIP are unchanged. The tables below are design examples, not imported or cleaned data. The catalogue is a snapshot; approach measurements may differ from catalogue measurements. Exact designation matching is a proposed linkage, not proof of identity. Unmatched approaches remain in the design.

Catalogue designation duplicates: 0; catalogue ID duplicates: 0; approach ID duplicates: 0.

## UNF
Construct a conceptual nested view from the two flat CSVs: one asteroid with a repeating list of approaches. This is not a claim that either source is nested. Four real approach records are represented across three parent records. Blank values are shown as NULL.

| Designation | Catalogue ID | Class | Catalogue H | Approach list (ID; UTC date; AU) |
| --- | --- | --- | --- | --- |
| 2340 | a0002340 | ATE | 20.2 | 2340\|2168-10-22, 2168-10-22T13:24:00Z, 0.00529238773777494; 2340\|2086-10-21, 2086-10-21T16:07:00Z, 0.00551478534328831 |
| 33342 | a0033342 | ATE | 17.9 | 33342\|1956-12-16, 1956-12-16T23:15:00Z, 0.00905282002649392 |
| 69230 | a0069230 | APO | 17.5 | 69230\|1942-04-26, 1942-04-26T18:19:00Z, 0.00424152772523093 |

## 1NF
Remove the repeating approach group: each row contains one approach and scalar values. The approach ID is the observed single-column key; therefore this relation is already in 2NF with respect to that key. Each encounter ID alone determines its observation.

| Approach ID (PK) | Designation | Catalogue ID | Class | Catalogue H | Approach H | UTC date | Distance AU |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2340\|2168-10-22 | 2340 | a0002340 | ATE | 20.2 | 20.41 | 2168-10-22T13:24:00Z | 0.00529238773777494 |
| 2340\|2086-10-21 | 2340 | a0002340 | ATE | 20.2 | 20.41 | 2086-10-21T16:07:00Z | 0.00551478534328831 |
| 33342\|1956-12-16 | 33342 | a0033342 | ATE | 17.9 | 18.02 | 1956-12-16T23:15:00Z | 0.00905282002649392 |
| 69230\|1942-04-26 | 69230 | a0069230 | APO | 17.5 | 17.68 | 1942-04-26T18:19:00Z | 0.00424152772523093 |

## 2NF
No partial dependency exists for the single-column approach key. The four rows remain unchanged at this stage; the transitive dependency through designation is addressed in 3NF.

| Approach ID (PK) | Designation | Catalogue ID | Class | Catalogue H | Approach H | UTC date | Distance AU |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2340\|2168-10-22 | 2340 | a0002340 | ATE | 20.2 | 20.41 | 2168-10-22T13:24:00Z | 0.00529238773777494 |
| 2340\|2086-10-21 | 2340 | a0002340 | ATE | 20.2 | 20.41 | 2086-10-21T16:07:00Z | 0.00551478534328831 |
| 33342\|1956-12-16 | 33342 | a0033342 | ATE | 17.9 | 18.02 | 1956-12-16T23:15:00Z | 0.00905282002649392 |
| 69230\|1942-04-26 | 69230 | a0069230 | APO | 17.5 | 17.68 | 1942-04-26T18:19:00Z | 0.00424152772523093 |

## 3NF
Remove the transitive dependency approach ID → designation → catalogue attributes. Catalogue identity and snapshot-specific values are stored separately from encounter observations. The proposed model uses five relations; snapshot separation is a lifecycle design choice, not a claim that every one-to-one split is required by 3NF.

| ASTEROID designation (PK) |
| --- |
| 2340 |
| 33342 |
| 69230 |


| CATALOGUE_OBJECT designation (PK/FK) | id (unique) | spkid | full_name | neo | pha |
| --- | --- | --- | --- | --- | --- |
| 2340 | a0002340 | 2002340 |   2340 Hathor (1976 UA) | Y | Y |
| 33342 | a0033342 | 2033342 |  33342 (1998 WT24) | Y | Y |
| 69230 | a0069230 | 2069230 |  69230 Hermes (1937 UB) | Y | Y |


| PHYSICAL_PROPERTIES designation (PK/FK) | H | diameter | albedo | diameter_sigma |
| --- | --- | --- | --- | --- |
| 2340 | 20.2 | 0.3 | NULL | NULL |
| 33342 | 17.9 | NULL | NULL | NULL |
| 69230 | 17.5 | NULL | NULL | NULL |


| ORBIT_SOLUTION designation (PK/FK) | orbit_id | epoch | class | e | sigma_e |
| --- | --- | --- | --- | --- | --- |
| 2340 | JPL 60 | 2453228.5 | ATE | .4498841655895494 | 1.0082E-7 |
| 33342 | JPL 182 | 2455439.5 | ATE | .4179388925142801 | 1.657E-8 |
| 69230 | 100 | 2459000.5 | APO | .6244786699261995 | 1.5431E-8 |


| CLOSE_APPROACH id (PK) | designation (FK) | date | distance_au | abs_magnitude_h |
| --- | --- | --- | --- | --- |
| 2340\|2168-10-22 | 2340 | 2168-10-22T13:24:00Z | 0.00529238773777494 | 20.41 |
| 2340\|2086-10-21 | 2340 | 2086-10-21T16:07:00Z | 0.00551478534328831 | 20.41 |
| 33342\|1956-12-16 | 33342 | 1956-12-16T23:15:00Z | 0.00905282002649392 | 18.02 |
| 69230\|1942-04-26 | 69230 | 1942-04-26T18:19:00Z | 0.00424152772523093 | 17.68 |

The example tables are projections; the complete field mapping follows. Catalogue object, physical properties and orbit solution are optional for approach-only asteroids. Each approach references exactly one asteroid. Orbit ID is not assumed globally unique. No many-to-many relationship is established by these sources.

## Raw field mapping and Phase IV conversion checklist
No conversion is performed here. Preserve source-specific H, names and diameter values separately. Keep alternate units as reported source observations pending rounding checks; do not assume exact equality.

| Source | Raw field | Target | Phase IV action |
| --- | --- | --- | --- |
| Catalogue | id | CATALOGUE_OBJECT.id | Text identifier/code |
| Catalogue | spkid | CATALOGUE_OBJECT.spkid | Text identifier/code |
| Catalogue | full_name | CATALOGUE_OBJECT.full_name | Text identifier/code |
| Catalogue | pdes | ASTEROID.designation | Text identifier/code |
| Catalogue | name | CATALOGUE_OBJECT.name | Text identifier/code |
| Catalogue | prefix | CATALOGUE_OBJECT.prefix | Text identifier/code |
| Catalogue | neo | CATALOGUE_OBJECT.neo | Text identifier/code |
| Catalogue | pha | CATALOGUE_OBJECT.pha | Text identifier/code |
| Catalogue | H | PHYSICAL_PROPERTIES.H | Parse NUMBER; blank to NULL |
| Catalogue | diameter | PHYSICAL_PROPERTIES.diameter | Parse NUMBER; blank to NULL |
| Catalogue | albedo | PHYSICAL_PROPERTIES.albedo | Parse NUMBER; blank to NULL |
| Catalogue | diameter_sigma | PHYSICAL_PROPERTIES.diameter_sigma | Parse NUMBER; blank to NULL |
| Catalogue | orbit_id | ORBIT_SOLUTION.orbit_id | Text identifier/code |
| Catalogue | epoch | ORBIT_SOLUTION.epoch | Parse NUMBER; blank to NULL |
| Catalogue | epoch_mjd | ORBIT_SOLUTION.epoch_mjd | Parse NUMBER; blank to NULL |
| Catalogue | epoch_cal | ORBIT_SOLUTION.epoch_cal | Parse numeric calendar representation; validate before date conversion |
| Catalogue | equinox | ORBIT_SOLUTION.equinox | Text identifier/code |
| Catalogue | e | ORBIT_SOLUTION.e | Parse NUMBER; blank to NULL |
| Catalogue | a | ORBIT_SOLUTION.a | Parse NUMBER; blank to NULL |
| Catalogue | q | ORBIT_SOLUTION.q | Parse NUMBER; blank to NULL |
| Catalogue | i | ORBIT_SOLUTION.i | Parse NUMBER; blank to NULL |
| Catalogue | om | ORBIT_SOLUTION.om | Parse NUMBER; blank to NULL |
| Catalogue | w | ORBIT_SOLUTION.w | Parse NUMBER; blank to NULL |
| Catalogue | ma | ORBIT_SOLUTION.ma | Parse NUMBER; blank to NULL |
| Catalogue | ad | ORBIT_SOLUTION.ad | Parse NUMBER; blank to NULL |
| Catalogue | n | ORBIT_SOLUTION.n | Parse NUMBER; blank to NULL |
| Catalogue | tp | ORBIT_SOLUTION.tp | Parse NUMBER; blank to NULL |
| Catalogue | tp_cal | ORBIT_SOLUTION.tp_cal | Parse numeric calendar representation; validate before date conversion |
| Catalogue | per | ORBIT_SOLUTION.per | Parse NUMBER; blank to NULL |
| Catalogue | per_y | ORBIT_SOLUTION.per_y | Parse NUMBER; blank to NULL |
| Catalogue | moid | ORBIT_SOLUTION.moid | Parse NUMBER; blank to NULL |
| Catalogue | moid_ld | ORBIT_SOLUTION.moid_ld | Parse NUMBER; blank to NULL |
| Catalogue | sigma_e | ORBIT_SOLUTION.sigma_e | Parse NUMBER; blank to NULL |
| Catalogue | sigma_a | ORBIT_SOLUTION.sigma_a | Parse NUMBER; blank to NULL |
| Catalogue | sigma_q | ORBIT_SOLUTION.sigma_q | Parse NUMBER; blank to NULL |
| Catalogue | sigma_i | ORBIT_SOLUTION.sigma_i | Parse NUMBER; blank to NULL |
| Catalogue | sigma_om | ORBIT_SOLUTION.sigma_om | Parse NUMBER; blank to NULL |
| Catalogue | sigma_w | ORBIT_SOLUTION.sigma_w | Parse NUMBER; blank to NULL |
| Catalogue | sigma_ma | ORBIT_SOLUTION.sigma_ma | Parse NUMBER; blank to NULL |
| Catalogue | sigma_ad | ORBIT_SOLUTION.sigma_ad | Parse NUMBER; blank to NULL |
| Catalogue | sigma_n | ORBIT_SOLUTION.sigma_n | Parse NUMBER; blank to NULL |
| Catalogue | sigma_tp | ORBIT_SOLUTION.sigma_tp | Parse NUMBER; blank to NULL |
| Catalogue | sigma_per | ORBIT_SOLUTION.sigma_per | Parse NUMBER; blank to NULL |
| Catalogue | class | ORBIT_SOLUTION.class | Text identifier/code |
| Catalogue | rms | ORBIT_SOLUTION.rms | Parse NUMBER; blank to NULL |
| Approach | id | CLOSE_APPROACH.id | Preserve text; validate format |
| Approach | designation | ASTEROID.designation / CLOSE_APPROACH.designation | Preserve text; validate format |
| Approach | full_name | CLOSE_APPROACH.full_name | Preserve text; validate format |
| Approach | date | CLOSE_APPROACH.approach_utc | Parse the source timestamp and retain the supplied clock reading |
| Approach | distance_au | CLOSE_APPROACH.distance_au | Parse NUMBER; blank to NULL |
| Approach | distance_ld | CLOSE_APPROACH.distance_ld | Parse NUMBER; blank to NULL |
| Approach | distance_km | CLOSE_APPROACH.distance_km | Parse NUMBER; blank to NULL |
| Approach | distance_min_au | CLOSE_APPROACH.distance_min_au | Parse NUMBER; blank to NULL |
| Approach | distance_max_au | CLOSE_APPROACH.distance_max_au | Parse NUMBER; blank to NULL |
| Approach | velocity_km_s | CLOSE_APPROACH.velocity_km_s | Parse NUMBER; blank to NULL |
| Approach | abs_magnitude_h | CLOSE_APPROACH.abs_magnitude_h | Parse NUMBER; blank to NULL |
| Approach | diameter_km | CLOSE_APPROACH.diameter_km | Parse NUMBER; blank to NULL |
| Approach | time_uncertainty | CLOSE_APPROACH.time_uncertainty | Preserve text; validate format |
| Approach | url | CLOSE_APPROACH.url | Preserve text; validate format |

## Validation before implementation
Check designation aliases and collisions, source dates, catalogue key uniqueness, and unit rounding. If a designation is ambiguous, use a surrogate asteroid key and a verified identifier mapping instead. The current model is a single-catalogue-snapshot design; historical orbit solutions would require a separate snapshot key. Source licence verification and full quality reporting belong in the dataset card. Phase IV implements this design. See the physical dictionary for the final names and sizes.
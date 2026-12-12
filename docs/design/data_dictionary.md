# Night Watch physical data dictionary
Rukundo Kenny · 20252SEN454 · Group D

This design extends the five Phase II entities with configurable screening rules and alerts. Each entity describes one designation, snapshot, encounter, rule or alert. Its non-key values describe that row’s key. Encounter measurements remain source observations. Rule thresholds live in RISK_RULE instead of being repeated on alerts. Optional snapshots require no junction table because the source establishes no many-to-many relationship.

## ASTEROID
One source designation per asteroid. A natural key links both inputs, including designations present only in the encounters file.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| designation | VARCHAR2(64 CHAR) | No | PK; NOT NULL | Published asteroid designation. Preserve internal spaces and case. |

## CATALOGUE_OBJECT
One catalogue object record per designation. Store its independently unique source ID and its catalogue labels separately from events.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| designation | VARCHAR2(64 CHAR) | No | PK; FK → ASTEROID.designation; NOT NULL | Published asteroid designation. Preserve internal spaces and case. |
| id | VARCHAR2(80 CHAR) | No | UQ; NOT NULL | Source record identifier, unique in the supplied snapshot. |
| spkid | VARCHAR2(50 CHAR) | Yes | — | JPL SPK identifier stored as text. |
| full_name | VARCHAR2(260 CHAR) | Yes | — | Publishable catalogue label. |
| name | VARCHAR2(160 CHAR) | Yes | — | Named object, if one was assigned. |
| prefix | VARCHAR2(12 CHAR) | Yes | — | Source designation prefix. |
| neo | VARCHAR2(1 CHAR) | Yes | CK neo IN ('Y', 'N') | Near-Earth classification flag from the catalogue. |
| pha | VARCHAR2(1 CHAR) | Yes | CK pha IN ('Y', 'N') | Potentially hazardous classification flag from the catalogue. |

## PHYSICAL_PROPERTIES
One set of physical observations per catalogue designation. Missing measurements are valid and retain NULL.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| designation | VARCHAR2(64 CHAR) | No | PK; FK → ASTEROID.designation; NOT NULL | Published asteroid designation. Preserve internal spaces and case. |
| h | NUMBER | Yes | — | Catalogue absolute magnitude. |
| diameter | NUMBER | Yes | CK diameter > 0 | Catalogue diameter in kilometres. |
| albedo | NUMBER | Yes | — | Reported reflectivity; retain the source estimate. |
| diameter_sigma | NUMBER | Yes | CK diameter_sigma >= 0 | Reported diameter uncertainty in kilometres. |

## ORBIT_SOLUTION
One published orbit solution per catalogue designation. This table holds the snapshot, including distinct reported unit fields and uncertainties.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| designation | VARCHAR2(64 CHAR) | No | PK; FK → ASTEROID.designation; NOT NULL | Published asteroid designation. Preserve internal spaces and case. |
| orbit_id | VARCHAR2(80 CHAR) | Yes | — | Source orbit solution identifier, which may recur across objects. |
| epoch | NUMBER | Yes | — | Epoch in Julian days. |
| epoch_mjd | NUMBER | Yes | — | Epoch in modified Julian days. |
| epoch_cal | NUMBER | Yes | — | Published numeric calendar epoch with fractional day; retained as reported. |
| equinox | VARCHAR2(20 CHAR) | Yes | — | Reference equinox of the solution. |
| e | NUMBER | Yes | — | Orbital eccentricity. |
| a | NUMBER | Yes | — | Semimajor axis in AU. |
| q | NUMBER | Yes | — | Perihelion distance in AU. |
| i | NUMBER | Yes | — | Inclination in degrees. |
| om | NUMBER | Yes | — | Longitude of the ascending node in degrees. |
| w | NUMBER | Yes | — | Argument of perihelion in degrees. |
| ma | NUMBER | Yes | — | Mean anomaly in degrees. |
| ad | NUMBER | Yes | — | Aphelion distance in AU. |
| n | NUMBER | Yes | — | Mean motion in degrees per day. |
| tp | NUMBER | Yes | — | Perihelion passage in Julian days. |
| tp_cal | NUMBER | Yes | — | Published numeric calendar perihelion with fractional day. |
| per | NUMBER | Yes | — | Reported period in days. |
| per_y | NUMBER | Yes | — | Reported period in years. |
| moid | NUMBER | Yes | — | Minimum orbit intersection distance in AU. |
| moid_ld | NUMBER | Yes | — | Reported minimum orbit intersection distance in lunar distances. |
| sigma_e | NUMBER | Yes | — | Reported uncertainty for e, using the source measurement units. |
| sigma_a | NUMBER | Yes | — | Reported uncertainty for a, using the source measurement units. |
| sigma_q | NUMBER | Yes | — | Reported uncertainty for q, using the source measurement units. |
| sigma_i | NUMBER | Yes | — | Reported uncertainty for i, using the source measurement units. |
| sigma_om | NUMBER | Yes | — | Reported uncertainty for om, using the source measurement units. |
| sigma_w | NUMBER | Yes | — | Reported uncertainty for w, using the source measurement units. |
| sigma_ma | NUMBER | Yes | — | Reported uncertainty for ma, using the source measurement units. |
| sigma_ad | NUMBER | Yes | — | Reported uncertainty for ad, using the source measurement units. |
| sigma_n | NUMBER | Yes | — | Reported uncertainty for n, using the source measurement units. |
| sigma_tp | NUMBER | Yes | — | Reported uncertainty for tp, using the source measurement units. |
| sigma_per | NUMBER | Yes | — | Reported uncertainty for per, using the source measurement units. |
| class | VARCHAR2(20 CHAR) | Yes | — | Catalogue orbit classification code. |
| rms | NUMBER | Yes | — | Root mean square residual for the orbit fit. |

## CLOSE_APPROACH
One dated encounter per source ID. Encounter-source measurements are kept separately from catalogue-source observations.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| id | VARCHAR2(110 CHAR) | No | PK; NOT NULL | Source event identifier, stable across imports. |
| designation | VARCHAR2(64 CHAR) | No | FK → ASTEROID.designation; NOT NULL | Published asteroid designation. Preserve internal spaces and case. |
| full_name | VARCHAR2(260 CHAR) | Yes | — | Label as given in the encounter source. |
| approach_utc | TIMESTAMP(0) | Yes | — | Original clock reading as supplied. See the time-scale qualification in the dataset card. New operator entries use UTC. |
| distance_au | NUMBER | Yes | CK distance_au >= 0 | Nominal approach distance in AU. |
| distance_ld | NUMBER | Yes | — | Nominal distance in lunar distances as reported. |
| distance_km | NUMBER | Yes | — | Nominal distance in kilometres as reported. |
| distance_min_au | NUMBER | Yes | CK distance_range | Lower estimate in AU. |
| distance_max_au | NUMBER | Yes | CK distance_range | Upper estimate in AU. |
| velocity_km_s | NUMBER | Yes | CK velocity_km_s >= 0 | Relative speed in kilometres per second. |
| abs_magnitude_h | NUMBER | Yes | — | Absolute magnitude from the encounter source. |
| diameter_km | NUMBER | Yes | CK diameter_km > 0 | Diameter in kilometres from the encounter source. |
| time_uncertainty | VARCHAR2(100 CHAR) | Yes | — | Published timing uncertainty label. |
| url | VARCHAR2(1000 CHAR) | Yes | — | Source object link. |

## RISK_RULE
One threshold per screening category. A unique priority makes ordering deterministic. Numerical limits are configuration, independent of encounter rows.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| severity | VARCHAR2(10 CHAR) | No | PK; CK severity IN ('HIGH', 'WATCH'); NOT NULL | Monitoring category used by the rule configuration. |
| priority | NUMBER | No | UQ; CK priority > 0 AND priority = TRUNC(priority); NOT NULL | Evaluation order for overlapping thresholds. |
| max_au | NUMBER | No | CK max_au > 0; NOT NULL | Inclusive distance threshold in AU. |

## ALERT
One monitoring alert per linked encounter. The sequence key lets the alert survive removal of its optional encounter FK. The category and workflow depend on the alert.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| alert_id | NUMBER | No | PK; DEFAULT nw_alert_seq.NEXTVAL; NOT NULL | Surrogate identifier retained when its approach link is cleared. |
| approach_id | VARCHAR2(110 CHAR) | Yes | UQ; FK → CLOSE_APPROACH.id | Source event link. Retained as NULL after the event is deleted. |
| severity | VARCHAR2(10 CHAR) | No | FK → RISK_RULE.severity; NOT NULL | Monitoring category at evaluation time. |
| status | VARCHAR2(12 CHAR) | No | CK status IN ('OPEN', 'ACKNOWLEDGED'); DEFAULT 'OPEN'; NOT NULL | Operator workflow status. New alerts start OPEN. |
| created_at | TIMESTAMP(6) WITH TIME ZONE | No | DEFAULT SYSTIMESTAMP; NOT NULL | Original recorded creation time. |

## Referential actions

| Rule | Oracle support | What happens | When to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Yes | Oracle deletes the dependent child rows. | Use when the child has no independent lifecycle. |
| ON DELETE SET NULL | Yes, with a nullable FK | Oracle clears the child reference and leaves the record. | Use for retained history that can outlive its parent. |
| NO ACTION / RESTRICT | Default behavior. Omit the clause. | Oracle rejects deletion while a dependent row exists. | Use where operations must preserve referenced identity. |
| ON UPDATE CASCADE | Oracle has no FK clause for it. | A change to a referenced key is rejected while children reference it. | Keep identifiers stable and use a controlled migration for verified corrections. |

| Foreign key | Child | Parent | Rule | Reason |
|---|---|---|---|---|
| fk_catalogue_object_asteroid | CATALOGUE_OBJECT.designation | ASTEROID.designation | NO ACTION | Catalogue identity must be removed deliberately before deleting the asteroid. |
| fk_physical_properties_asteroid | PHYSICAL_PROPERTIES.designation | ASTEROID.designation | CASCADE | A physical snapshot has no independent identity. |
| fk_orbit_solution_asteroid | ORBIT_SOLUTION.designation | ASTEROID.designation | CASCADE | An orbit snapshot has no independent identity. |
| fk_close_approach_asteroid | CLOSE_APPROACH.designation | ASTEROID.designation | NO ACTION | Keep the asteroid identity while a recorded encounter refers to it. |
| fk_alert_close_approach | ALERT.approach_id | CLOSE_APPROACH.id | SET NULL | Keep the alert and its acknowledgement after removal of the encounter. |
| fk_alert_risk_rule | ALERT.severity | RISK_RULE.severity | NO ACTION | Preserve the category used by existing alerts. |

Use immutable published keys for operations.
For a verified correction, insert the replacement parent first.
Move dependent records in one transaction, checking unique keys and audit requirements.
Remove the old parent only after validation, and roll back any failed correction.

## Indexes

| Index | Reason |
|---|---|
| PK and UQ indexes | Enforce identity and uniqueness. The three snapshot PKs also index their shared designation FKs. The alert approach UQ also indexes its FK. |
| IDX_CLOSE_APPROACH_DES_DATE | Leads on designation for its FK and supports per-object chronological lookups. |
| IDX_CLOSE_APPROACH_DISTANCE | Supports distance ranges and the nearest-encounter report. |
| IDX_ALERT_SEVERITY | Indexes the rule FK and supports alert filtering by category. |

## Views

- VW_APPROACH_REPORT joins encounter, catalogue, physical and orbital data. LEFT JOIN keeps unmatched events visible.
- VW_APPROACH_MONTHLY groups dated encounters by the month printed in the feed.
- VW_OPEN_ALERTS uses WITH READ ONLY so reporting users have a fixed, non-updatable access path.

## Loading and validation

The external and staging tables are text-only, repeat the original CSV columns, and carry no business keys. SRC_DATE represents the input date column. Normalizing views trim outer spaces, canonicalize typed codes and select one row per source key. Equals on designation is exact after outer-space trimming. Any numeric, UTC timestamp, flag or width error stops the load. The scripts report cleaned records, duplicates, absent keys and unmatched objects. The original files stay unchanged.

## Phase VI additions

HOLIDAYS gives each blocked calendar day a single name. The midnight date is a natural primary key. The name depends on that whole date. The calendar stands independently of event time.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| holiday_date | DATE | No | PK, CK midnight | Compare whole Kigali days even if callers supply a time. |
| holiday_name | VARCHAR2(150 CHAR) | No | NN | The holiday or observed-day label explains the calendar entry. |

AUDIT_LOG stores one policy decision per protected DML statement. Its independent sequence key distinguishes simultaneous attempts. The fields describe the decision at that instant. There is deliberately no foreign key back to the affected record because that record may never exist or may roll back.

| Column | Oracle type | NULL? | Constraint | Why / description |
|---|---|---|---|---|
| audit_id | NUMBER | No | PK, default NW_AUDIT_SEQ.NEXTVAL | Preserve each attempt independently. |
| database_user | VARCHAR2(128 CHAR) | No | NN | Identify the login even inside a definer-rights procedure. |
| attempted_at | TIMESTAMP(6) WITH TIME ZONE | No | NN | Preserve the real wall-clock instant. |
| effective_date | DATE | No | NN | Distinguish owner test dates from the actual time. |
| pdb_name | VARCHAR2(128 CHAR) | No | NN | Identify the container used in the lab. |
| table_name | VARCHAR2(128 CHAR) | No | NN | Identify the protected target. |
| operation | VARCHAR2(6 CHAR) | No | CK INSERT, UPDATE or DELETE | Limit the audit to DML statement types. |
| result | VARCHAR2(7 CHAR) | No | CK ALLOWED or DENIED | Record the calendar decision independently of transaction outcome. |
| reason | VARCHAR2(200 CHAR) | No | NN | Explain the result to an operator. |

IDX_AUDIT_LOG_ATTEMPTED_AT supports time-window investigations. The calendar and audit primary keys use unique indexes in NIGHTWATCH_IDX. VW_NW_HEALTH exposes the real session and policy. VW_NW_AUDIT restricts access to a read-only projection. VW_NW_ENCOUNTERS joins the report to current in-band alert rows and computes lunar distances. Historical alerts without a qualifying encounter remain in ALERT and leave the active queue.

## Source lineage

The two external tables and their text staging copies are import infrastructure. Every raw field listed in normalization.md uses VARCHAR2(4000 BYTE), nullable, in the source column order. The approach date enters as SRC_DATE. The two normalization views remove outer spaces and canonicalize flags. Two cleaned views validate and convert typed values. Unit variants and uncertainty estimates are retained as independently rounded source measurements. Application distance calculations use AU.

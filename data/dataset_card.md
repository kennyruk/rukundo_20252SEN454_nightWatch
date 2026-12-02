# Dataset card — Night Watch

## Provenance

| Item | Close approaches | Asteroid catalogue |
|---|---|---|
| Source | [AIDb](https://aidb.si/d/asteroid-close-approaches-to-earth) | [Kaggle](https://www.kaggle.com/datasets/sakhawat18/asteroid-dataset) |
| Format | CSV | ZIP containing dataset.csv |
| File size (bytes) | 1797890 | 191144133 |
| Records | 7747 | 958524 |
| Columns | 14 | 45 |
| Record grain | One close approach | One catalogue object snapshot |
| Licence | Not independently verified | Not independently verified |
| Collection date | Original download date unconfirmed; supplied by 2026-12-02 | Original download date unconfirmed; supplied by 2026-12-02 |

Scientific object names are not personal identifiers. No anonymization is indicated. Original files remain unchanged.

## Quality assessment

- Exact duplicate rows (zero inferred from unique source IDs): approach 0; catalogue 0.
- Duplicate identifiers: approach id 0; catalogue id 0; catalogue pdes 0.
- Distinct approach designations: 6142. Exact designation matches: 3231; unmatched: 4516.
- Invalid approach timestamps: 0.

Blank or whitespace-only fields are counted below; no values were changed.

### Close approaches

| Field | Missing | Percent |
|---|---:|---:|
| id | 0 | 0.00% |
| designation | 0 | 0.00% |
| full_name | 0 | 0.00% |
| date | 0 | 0.00% |
| distance_au | 0 | 0.00% |
| distance_ld | 0 | 0.00% |
| distance_km | 0 | 0.00% |
| distance_min_au | 0 | 0.00% |
| distance_max_au | 0 | 0.00% |
| velocity_km_s | 0 | 0.00% |
| abs_magnitude_h | 0 | 0.00% |
| diameter_km | 7686 | 99.21% |
| time_uncertainty | 0 | 0.00% |
| url | 0 | 0.00% |

### Catalogue

| Field | Missing | Percent |
|---|---:|---:|
| id | 0 | 0.00% |
| spkid | 0 | 0.00% |
| full_name | 0 | 0.00% |
| pdes | 0 | 0.00% |
| name | 936460 | 97.70% |
| prefix | 958506 | 100.00% |
| neo | 4 | 0.00% |
| pha | 19921 | 2.08% |
| H | 6263 | 0.65% |
| diameter | 822315 | 85.79% |
| albedo | 823421 | 85.91% |
| diameter_sigma | 822443 | 85.80% |
| orbit_id | 0 | 0.00% |
| epoch | 0 | 0.00% |
| epoch_mjd | 0 | 0.00% |
| epoch_cal | 0 | 0.00% |
| equinox | 0 | 0.00% |
| e | 0 | 0.00% |
| a | 0 | 0.00% |
| q | 0 | 0.00% |
| i | 0 | 0.00% |
| om | 0 | 0.00% |
| w | 0 | 0.00% |
| ma | 1 | 0.00% |
| ad | 4 | 0.00% |
| n | 0 | 0.00% |
| tp | 0 | 0.00% |
| tp_cal | 0 | 0.00% |
| per | 4 | 0.00% |
| per_y | 1 | 0.00% |
| moid | 19921 | 2.08% |
| moid_ld | 127 | 0.01% |
| sigma_e | 19922 | 2.08% |
| sigma_a | 19922 | 2.08% |
| sigma_q | 19922 | 2.08% |
| sigma_i | 19922 | 2.08% |
| sigma_om | 19922 | 2.08% |
| sigma_w | 19922 | 2.08% |
| sigma_ma | 19922 | 2.08% |
| sigma_ad | 19926 | 2.08% |
| sigma_n | 19922 | 2.08% |
| sigma_tp | 19922 | 2.08% |
| sigma_per | 19926 | 2.08% |
| class | 0 | 0.00% |
| rms | 2 | 0.00% |

## Phase IV checklist
Validate aliases before merging; retain unmatched encounters; preserve unknown measurements as null; validate numeric and timestamp conversions; compare alternate units and source-specific measurements. No cleaning performed.
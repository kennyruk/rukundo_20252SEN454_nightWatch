# Night Watch

**Rukundo Kenny · 20252SEN454 · Group D**  
AUCA · INSY 8311 Database Development with PL/SQL · Instructor Eric Maniraguha  
**Project PDB:** `d_20252sen454_kenny_nwatch_db`

Night Watch stores asteroid catalogue information and individual close approaches in Oracle. It keeps encounters even when an exact catalogue match is missing, then uses PL/SQL rules to put close approaches in a review queue. The Python interface is the project innovation.

## Problem and objectives

A catalogue describes an object, while a close-approach row describes one pass. An object can have many passes, and an exact join between the supplied sources would lose 4,516 encounters. The database keeps the object and encounter facts separate while preserving unmatched encounters.

The project aims to:

- normalize the source data to 3NF;
- keep each close approach searchable with its source measurements;
- apply configurable distance bands and let reviewers acknowledge alerts;
- enforce the work calendar, record policy decisions and compare row-by-row and set-based updates.

The HIGH and WATCH bands are local review priorities. They are not impact probabilities or public warnings.

## Data and design

| Source | Original size and rows | Loaded rows | Licence / attribution |
|---|---|---:|---|
| [Kaggle asteroid catalogue](https://www.kaggle.com/datasets/sakhawat18/asteroid-dataset) | 191,144,133 bytes · 958,524 objects | 22,895 selected objects | CC0 is reported by the linked secondary listing; the original Kaggle licence label was not directly available. |
| [AIDb close approaches](https://aidb.si/d/asteroid-close-approaches-to-earth) | 1,797,890 bytes · 7,747 approaches | 7,747 approaches | AIDb credits NASA/JPL CNEOS for the factual records. |

The large Kaggle archive is not included. Prepared staging files are in `data/staging/`; the large catalogue is stored in checked pieces and the runner reassembles it before use. The original AIDb CSV and quality checks are in `data/raw/` and [the dataset card](data/dataset_card.md). The dataset card also records missing values, exact-match counts, time conventions and source limitations.

**Phase I:** Draw.io (diagrams.net), UML activity diagram with swimlanes. The [published diagram link](docs/business_process/links.md) and [explanation](docs/business_process/business_process_explanation.pdf) describe the Data Services, Monitor Engine, Risk Operator and Administration lanes.

**Phase II:** [Normalization to 3NF](docs/design/normalization.md), [ERD](docs/design/erd.png), [editable ERD](docs/design/erd.drawio) and [data dictionary](docs/design/data_dictionary.md). `ASTEROID` links the catalogue and approach records; physical properties, orbit solutions, encounters, risk rules, alerts, holidays and audit history have separate tables.

## Build and run

Use Windows with Oracle Database XE 21c, SQL*Plus, TKPROF and Python 3.9 or newer. Python uses its standard library; no `pip` packages, APEX, ORDS, Flask or Node server are needed. See [START-HERE.md](START-HERE.md) for prerequisites and password prompts.

For a new local setup, run `RUN-NIGHT-WATCH.cmd` and choose **1**. The launcher runs the scripts in this order:

1. `database/setup/01_create_pdb.sql` through `07_stage_directory.sql` create or verify the PDB, accounts, tablespaces and import directory.
2. `database/ddl/01_create_tables.sql` through `04_views.sql` define tables, constraints, indexes and views.
3. `database/dml/05_staging_load.sql`, `06_clean.sql` and `07_load_tables.sql` stage, clean and load the data.
4. `plsql/functions/`, `plsql/packages/`, `plsql/procedures/` and `plsql/triggers/` compile the business logic and controls.
5. `database/tests/`, then `tests/00_check_compilation.sql` through `tests/06_innovation.sql`, check the schema, rules, roles, audit and interface calls.
6. `trace/01_row.sql` and `trace/02_bulk.sql` collect the two update traces; TKPROF formats the measurements for the Phase VI report.

After setup, choose **2** for a live session. The launcher asks for the `NW_EMPLOYEE_TEST` password and opens the app against `//localhost:1521/d_20252sen454_kenny_nwatch_db`. The employee can read the reports and use the approved record and acknowledgement procedures; direct base-table updates and policy changes are restricted. Choose **3** for the read-only CSV preview. Keep the terminal open while the app runs.

The setup logs in `tests/results/` confirm the PDB, data load and final ARCHIVELOG state. The 15 Python offline checks pass in this workspace. The Oracle policy-test and SQL Trace results must come from a live run on the project PDB; they are not inferred from the offline checks.

## PL/SQL and security

The procedures record encounters, acknowledge alerts and refresh the queue. Functions convert distance, classify an encounter and find a nearest approach. `NIGHT_WATCH_PKG` batches alert work; four analytic queries cover the requested comparisons and windows. `NW_NIGHTLY_MONITOR` checks the stored snapshot each day.

Triggers apply weekday and holiday rules and write decisions to an autonomous audit log. `NW_EMPLOYEE_TEST` uses approved routines, while `NW_READER_TEST` has read access without direct update rights. The Python service validates inputs and binds them; it does not accept arbitrary SQL from the browser. See [PL/SQL notes](plsql/README.md), [tests](tests/README.md) and [audit query](queries/audit_log.sql).

## Innovation

The interface is a local Python browser app in [`innovation/`](innovation/). It searches and displays encounters, records a new pass, acknowledges alerts and shows audit history. It also converts AU to kilometres and lunar distances. A future-approach countdown is an estimate because the source labels its timestamps TDB; the app does not convert them to UTC. The live UI screenshot is in [`innovation/screenshots/`](innovation/screenshots/).

The app connects to the project PDB through SQL*Plus using the employee account. It displays **Oracle connected** in live mode. Option 3 is only a read-only CSV preview. The live demo must use the student's own running PDB.

## Data pipeline, challenges and next steps

The [pipeline image](docs/pipeline/data_pipeline.png) and [editable drawing](docs/pipeline/data_pipeline.drawio) show the eight stages from the two source files through design, Oracle, PL/SQL, security and the Python interface to the review results. The diagram is an editable draft and must be redrawn and checked by the student before final submission, as required by the brief.

The main data issue was that 4,516 approaches did not have an exact catalogue designation match. The loader keeps those encounters instead of discarding them. The catalogue also has many missing names and physical measurements, so unknown values remain unknown. The Kaggle archive is large; the runnable project uses a selected staging file. Oracle external-table and trace paths depend on the local Windows XE installation, so the launcher checks local paths and logs each setup phase.

Next improvements would be a verified designation crosswalk, refreshed source snapshots with provenance dates, and a reviewed approach for showing scientific impact probabilities separately from the project's distance bands. The full Oracle trace comparison and the student's Phase VI feedback still need to be added after the live run.

## References

- AIDb. (n.d.). *Asteroid close approaches to Earth* [Data set]. https://aidb.si/d/asteroid-close-approaches-to-earth
- Chesley, S. R., Chodas, P. W., Milani, A., Valsecchi, G. B., & Yeomans, D. K. (2002). Quantifying the risk posed by potential Earth impacts. *Icarus, 159*, 423–432. https://cneos.jpl.nasa.gov/doc/chesley_impact_paper.html
- European Space Agency, Near-Earth Object Coordination Centre. (2026, January). *NEOCC newsletter*. https://neo.ssa.esa.int/documents/d/guest/newsletter-january-2026
- Hossain, M. S. (n.d.). *Asteroid dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/sakhawat18/asteroid-dataset
- Ministry of Foreign Affairs and International Cooperation, Republic of Rwanda. (n.d.). *The protocol handbook*. https://www.minaffet.gov.rw/fileadmin/user_upload/Minaffet/Publications/The_Protocol_Handbook.pdf
- NASA Jet Propulsion Laboratory. (n.d.). *SBDB query API*. Solar System Dynamics. https://ssd-api.jpl.nasa.gov/doc/sbdb_query.html
- NASA Jet Propulsion Laboratory. (n.d.). *Sentry: Earth impact monitoring*. https://cneos.jpl.nasa.gov/sentry/
- Roa, J., Farnocchia, D., & Chesley, S. R. (2021). *A novel approach to asteroid impact monitoring and hazard assessment* [Preprint]. arXiv. https://arxiv.org/abs/2108.03201

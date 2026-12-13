# Night Watch

**Rukundo Kenny · 20252SEN454 · Group D**  
AUCA · INSY 8311 Database Development with PL/SQL · Instructor Eric Maniraguha  
**Project PDB:** `d_20252sen454_kenny_nwatch_db`

Night Watch stores asteroid catalogue information and individual close approaches in Oracle. It keeps encounters even when an exact catalogue match is missing, then uses PL/SQL rules to put close approaches in a review queue. The Python interface is the project innovation.

## Phase 0 research and proposal

[Research log with eight sources](docs/research/research_log.md) · [Proposal in Markdown](docs/proposal/proposal.md) · [Two-page PDF](docs/proposal/Proposal.pdf) · [Proposal slides](docs/proposal/Phase-0-Proposal.pptx)

## Problem and objectives

The main objective is to give reviewers a complete history of recorded passes and a traceable way to prioritize them.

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

![Night Watch entity relationships](docs/design/erd.png)

## Build and run

Use Windows with Oracle Database XE 21c, SQL*Plus, TKPROF and Python 3.9 or newer. Python uses its standard library; no `pip` packages, APEX, ORDS, Flask or Node server are needed. Start the local XE service and listener. Run the launcher from the project root with local Oracle administration rights. Enter distinct owner, employee and reader passwords at the prompts. Keep credentials out of scripts and logs.

For a new local setup, run `RUN-NIGHT-WATCH.cmd` and choose **1**. The launcher runs the scripts in this order:

1. In [run.py](run.py), the launcher verifies the files and prepares the staging directory. Under `database/setup/` it runs 01, 02, 03, 07, 04_archive_log, 05 and then attempts 06 for EM Express. It verifies the owner connection with 05 again.
2. Run order for the schema is DDL 01–02, DML 05–06, then DML 07 for the first load or database test 10 for a repeat check. Indexes and views follow in DDL 03–04.
3. The launcher installs functions, the collection type, package specification and body, procedures 06–08 and the initial alert seed when needed. It then installs audit tables, policy code and triggers 01–05 and checks compilation.
4. Access control 06 precedes the dashboard SQL, nightly procedure, compilation check and scheduler job.
5. [Owner tests](tests/05_run_owner_tests.sql) run compilation, constraints, cascades, validation, business rules, policy, reports and analytics. Employee test 04 runs before reader test 03. The owner then runs the audit query and innovation test 06.
6. [Trace scripts](trace/) run 01 then 02. Check for both TKPROF outputs and the comparison before relying on the refreshed report. Option 6 retries tracing.

After setup, choose **2** for a live session. The launcher asks for the `NW_EMPLOYEE_TEST` password and opens the app against `//localhost:1521/d_20252sen454_kenny_nwatch_db`. The employee can read the reports and use the approved record and acknowledgement procedures; direct base-table updates and policy changes are restricted. Choose **3** for the read-only CSV preview. Keep the terminal open while the app runs.

The [available logs](tests/results/) cover owner setup, EM Express, archive configuration and offline checks. Verify loading against the [expected results](tests/README.md) on the local PDB. The 15 Python offline checks pass in this workspace. The Oracle policy-test and SQL Trace results must come from a live run on the project PDB; they are not inferred from the offline checks.

## PL/SQL and security

The procedures record encounters, acknowledge alerts and refresh the queue. Functions convert distance, classify an encounter and find a nearest approach. `NIGHT_WATCH_PKG` batches alert work; four analytic queries cover the requested comparisons and windows. `NW_NIGHTLY_MONITOR` checks the stored snapshot each day.

Triggers apply weekday and holiday rules and write decisions to an autonomous audit log. `NW_EMPLOYEE_TEST` uses approved routines, while `NW_READER_TEST` has read access without direct update rights. The Python service validates inputs and binds them; it does not accept arbitrary SQL from the browser. See [PL/SQL notes](plsql/README.md), [tests](tests/README.md) and [audit query](queries/audit_log.sql).

## Innovation

The interface is a local Python browser app in [`innovation/`](innovation/). It searches and displays encounters, records a new pass, acknowledges alerts and shows audit history. It also converts AU to kilometres and lunar distances. A future-approach countdown is an estimate because the source labels its timestamps TDB; the app does not convert them to UTC. The live UI screenshot is in [`innovation/screenshots/`](innovation/screenshots/).

The app connects to the project PDB through SQL*Plus using the employee account. It displays **Oracle connected** in live mode. Option 3 is only a read-only CSV preview. The live demo must use the student's own running PDB.

## Data pipeline, challenges and next steps

The [pipeline image](docs/pipeline/data_pipeline.png) and [editable drawing](docs/pipeline/data_pipeline.drawio) show the eight stages from the two source files through design, Oracle, PL/SQL, security and the Python interface to the review results. The diagram is an editable draft and must be redrawn and checked by the student before final submission, as required by the brief.

### Challenges

- **Matching the two datasets.** Of the 7,747 close approaches, 4,516 had no exact match in the asteroid catalogue. An inner join would have dropped more than half the encounters. I kept each encounter under its source designation so reviewers can still find it even when catalogue details are missing.
- **Handling missing measurements.** Some asteroids have no recorded diameter. I kept those values as `NULL` because entering zero would distort averages and make an unknown diameter look like a measurement.
- **Tracking repeat visits.** The same asteroid can pass Earth several times. I stored each pass in `CLOSE_APPROACH` and linked it to `ASTEROID` so a new observation preserves the dates and distances of earlier passes.

### Future improvements

- **Search by alternative names.** Add a table of verified aliases so reviewers can find the same asteroid under different designations without accidentally merging unrelated objects.
- **Keep observations up to date.** Import new NASA/JPL records on a schedule, check for duplicates and display the last successful update on the dashboard.
- **Make repeat visits easier to compare.** Add a chart showing each pass by date and miss distance. Reviewers could quickly spot the closest recorded pass and open its measurements.

## Final presentation

[Group D presentation](docs/presentation/GroupD_20252SEN454_Kenny_NightWatch_presentation.pptx) · [Demo notes](docs/defence.md)

## References

- AIDb. (n.d.). *Asteroid close approaches to Earth* [Data set]. https://aidb.si/d/asteroid-close-approaches-to-earth
- Chesley, S. R., Chodas, P. W., Milani, A., Valsecchi, G. B., & Yeomans, D. K. (2002). Quantifying the risk posed by potential Earth impacts. *Icarus, 159*, 423–432. https://cneos.jpl.nasa.gov/doc/chesley_impact_paper.html
- European Space Agency, Near-Earth Object Coordination Centre. (2026, January). *NEOCC newsletter*. https://neo.ssa.esa.int/documents/d/guest/newsletter-january-2026
- Hossain, M. S. (n.d.). *Asteroid dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/sakhawat18/asteroid-dataset
- Ministry of Foreign Affairs and International Cooperation, Republic of Rwanda. (n.d.). *The protocol handbook*. https://www.minaffet.gov.rw/fileadmin/user_upload/Minaffet/Publications/The_Protocol_Handbook.pdf
- NASA Jet Propulsion Laboratory. (n.d.). *SBDB query API*. Solar System Dynamics. https://ssd-api.jpl.nasa.gov/doc/sbdb_query.html
- NASA Jet Propulsion Laboratory. (n.d.). *Sentry: Earth impact monitoring*. https://cneos.jpl.nasa.gov/sentry/
- Roa, J., Farnocchia, D., & Chesley, S. R. (2021). *A novel approach to asteroid impact monitoring and hazard assessment* [Preprint]. arXiv. https://arxiv.org/abs/2108.03201

# Night Watch PL/SQL

Rukundo Kenny · 20252SEN454 · Group D

| Object | Database responsibility | Inputs and outputs | Boundary or error |
|---|---|---|---|
| PR_RECORD_APPROACH | Store an encounter and ensure its alert exists. The parent, encounter and alert form one unit. | IN designation, UTC time and distance. IN OUT encounter ID, trimmed on success. OUT screening severity. | Missing inputs or negative distance give ORA-20107. A duplicate ID gives ORA-20108. The procedure rolls back to its savepoint. |
| PR_ACKNOWLEDGE_ALERT | Update OPEN to ACKNOWLEDGED and return the current status. Repeating the call leaves an acknowledged alert in that state. | IN alert ID. OUT status. | Invalid whole-number ID gives ORA-20109. Missing row gives ORA-20110. |
| PR_REFRESH_ALERTS | Re-evaluate encounters against the current rule configuration. | IN batch size. OUT count of inserted or reclassified alerts. | ORA-20106 for an unsupported batch size. A failed batch rolls back the refresh. |
| FN_DISTANCE_LD | Convert AU using fixed AU and mean lunar-distance constants so reports agree. | IN AU. Returns approximate lunar distances. | Zero returns zero. NULL returns NULL. A negative value gives ORA-20101. |
| FN_SEVERITY | Return the highest-priority configured distance category. | IN distance in AU. Returns a rule category or NULL. | Thresholds are inclusive. Negative values give ORA-20101. |
| FN_NEAREST_APPROACH | Look up the nearest known nominal approach for a designation with deterministic ties. | IN designation. Returns the source approach ID or NULL. | A blank designation gives ORA-20103. No result gives NULL. |

The rules belong in the database because data loads, triggers, jobs and applications share the same tables and must get the same results. Categories are screening labels for this exercise. They describe distance against a configured threshold and do not quantify impact probability. Rule limits and priority live in RISK_RULE. Existing alerts preserve their acknowledgement and history when an encounter ceases to qualify. Alert severity is refreshed for encounters that still match a rule.

Parameters and working variables use column %TYPE anchors where they exchange schema values. The package's SQL collection accommodates source IDs up to 4,000 characters. If the schema changes beyond that limit, review the collection and external-file definitions as well. Object names use PR_, FN_, and a _PKG suffix. Cursors use C_, exceptions E_, parameters P_, variables L_, and session-private package state G_. The naming exposes scope while reviewing code.

NIGHT_WATCH_PKG groups two entry points and keeps the SQL MERGE in a private helper. The explicit cursor fetches bounded batches with BULK COLLECT. Each batch executes one set-based merge and the transaction caller decides when to commit. The loader commits the initial data and alert snapshots after successful validation. The test script uses SAVEPOINT and ROLLBACK, including an attempted record that inserts a new parent before hitting a duplicate encounter. The caller sees unexpected Oracle errors. Policy denials pass through the business procedures with their original message.

| Window function | Business decision |
|---|---|
| DENSE_RANK | Prioritize each asteroid's nearest recorded approach while retaining equal-distance ties. |
| LAG | Compare the current nominal distance with the previous encounter and flag large changes for inspection. |
| SUM OVER | Review accumulated encounter records by month. |
| LEAD | Compare gaps between known encounters and plan which dates to monitor. |

Run `tests/00_check_compilation.sql` to list status and compiler errors. `tests/01_business_logic.sql` prints labeled assertions for typical inputs, boundary values, invalid cases and rollback. The combined runner records the Oracle output in `tests/results/suite.log`. The installed triggers use an owner-only simulated Sunday for controlled fixture writes. The remaining policy and role tests use separate dates or real account sessions.

PR_NIGHTLY_MONITOR is the fourth procedure. It takes no arguments. An aggregate finds missing and mismatched alerts, and a date check permits a refresh only when writes are allowed. This dedicated job commits its own work or rolls it back and rethrows an error to Scheduler. Each browser request also owns its own session and commits only after the selected procedure returns successfully. The audit package alone commits separately to retain denied attempts. See `tests/06_innovation.sql` for an idempotence check and the actual job history query.

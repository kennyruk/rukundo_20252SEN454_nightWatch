# Expected and actual results

Option 5 writes no Oracle data. The bundled `results/offline.txt` is the offline check transcript. Run option 1 on the local XE machine to collect actual Oracle output under `tests/results/`. A negative case passes only if the expected rejection occurs. Unhandled Oracle errors and failed assertions stop the main test run. Each repeat refreshes logs for the steps it executes. Keep your first-run evidence before repeating.

| Check | Expected initial result | Actual evidence after option 1 |
|---|---|---|
| Setup | Correct PDB, KENNY_ADMIN, READ WRITE, both quotas unlimited, growth 10 MB, max 1 GB/500 MB/500 MB | `phase3.log`, `owner_setup.log` and `em.log` |
| Staging | 22,895 catalogue rows and 7,747 approach rows, zero invalid cells | `staging.log` |
| Reconciliation | 26,503 initial designations, 7,747 input passes accounted for, 4,516 without catalogue matches, zero orphan references | `first_load.log` or `repeat_load_check.log` and `owner.log` |
| Index | Same predicate before and after the distance index. Report the actual plan chosen by Oracle | `index_plans.log` on initial creation |
| Constraints | ORA-00001 for duplicate PK/UQ, ORA-01400 for NULL, ORA-02291 for missing parent, ORA-02290 for a bad flag. Omitted status defaults to OPEN | `owner.log`, from `database/tests/08_constraint_tests.sql` |
| Delete | Physical child removed, linked parent protected by ORA-02292, retained alert link set to NULL | `owner.log`, from `database/tests/09_cascade_tests.sql` |
| Compile | No compiler errors and no invalid object | `programs.log`, `installation.log` and `owner.log` |
| Business logic | 1 AU ≈ 389 LD. HIGH through 0.002 AU. WATCH through 0.005 AU. Invalid values fail. Acknowledgement is repeatable. Failed duplicate leaves no parent and the final rollback removes the fixture | `owner.log`, from `01_business_logic.sql` |
| Policy | Tuesday and holiday denied, Sunday allowed. All seven encounter decisions survive rollback. A quoted condition matches no designation and the known record still resolves | `owner.log`, from `02_policy_and_audit.sql` |
| Roles | Reader can query and receives ORA-01031 on UPDATE. Employee can call the procedure, with success or ORA-20200 according to the actual day | `reader.log` and `employee.log` |
| Innovation | Original rows yield 1,354 HIGH and 2,260 WATCH. Both scans leave a reconciled queue unchanged. Job is enabled | `audit_and_job.log` |
| SQL Trace | Both sessions roll back 100 changed alerts. Compare measured statistics for the two marked statements | `row_trace.log`, `bulk_trace.log` and the two `trace/*_tkprof.txt` files |

`suite.log` includes the whole owner session. `owner.log` is its SQL*Plus spool. The analytics, lineage and views appear after the assertions. Some Oracle error text is expected inside a labelled PASS result. The owner test date is isolated to its session. Program tests roll back business fixtures, while autonomous audit entries and used sequence numbers remain.

The live check assumes the original screening thresholds. User-entered observations may raise the displayed totals. Run the baseline tests first. If you keep the full extracted source, `py -3 tools/prepare_data.py data/raw/dataset.csv --output rebuilt` regenerates staging files in a separate directory for comparison. Keep the CSV bytes unchanged.

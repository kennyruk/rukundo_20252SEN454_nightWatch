# Night Watch verification · 13 December 2026

The [live dashboard](../../innovation/screenshots/02-live-encounters.webp) displayed **Oracle connected**, 26,504 distinct designations and 7,748 encounters. This verifies the dashboard read path. The screenshot does not show the full role and policy test suite.

The [Oracle 21c TKPROF report](../../trace/row_tkprof.txt) records 100 executions of the row-by-row UPDATE affecting 100 alerts, with 0.02 seconds of CPU time and 0.04 seconds elapsed for the execute calls. The trace includes a rollback to NW_TRACE_TX. The local diagnostic path has been removed.

The [TKPROF comparison](../../trace/comparison.md) shows that the set-based UPDATE processed the same row count in one execution.

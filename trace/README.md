# Measuring two transactions

Option 1 or 6 runs 01_row.sql and 02_bulk.sql as KENNY_ADMIN in separate local SQL*Plus sessions. Each uses a controlled non-holiday Sunday, changes the first 100 open alerts in ID order, and rolls back. Policy audit rows persist. Keep other writers idle until both runs finish. Oracle writes the raw files under its diagnostic directory. The Windows account must be able to read them.

TKPROF formats the marked UPDATE calls into row_tkprof.txt and bulk_tkprof.txt. The launcher produces comparison.md with counts, CPU and elapsed seconds and adds the table to the report. A rounded zero is below the reported precision. The row loop also has a cursor SELECT with its own fetch times. Examine recursive audit SQL before attributing differences only to PL/SQL loop overhead. Keep diagnostic paths and raw traces private.

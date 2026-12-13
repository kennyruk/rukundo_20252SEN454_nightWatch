# Night Watch TKPROF comparison

Oracle 21c · 13 December 2026 · UPDATE execute statistics

| Method | Executions | Rows | CPU (s) | Elapsed (s) | Consistent reads |
|---|---:|---:|---:|---:|---:|
| [Row by row](row_tkprof.txt) | 100 | 100 | 0.02 | 0.04 | 200 |
| [Set based](bulk_tkprof.txt) | 1 | 100 | 0.00 | 0.00 | 40 |

Both runs updated 100 alerts and rolled back to NW_TRACE_TX. The set-based statement used 99 fewer executions and 80% fewer consistent reads for the UPDATE. It also selected the target rows inside the statement. The row loop used a separate cursor whose cost is excluded from this table.

For this batch, the set-based statement is preferable. TKPROF rounds timings to two decimal places, so 0.00 does not establish zero runtime or an exact speedup. These measurements cover one run per method and exclude rollback.

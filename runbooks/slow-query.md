# Runbook: Slow query
1. Run EXPLAIN ANALYZE and look for sequential scans on large tables.
2. Add the index with CREATE INDEX CONCURRENTLY so writes are not blocked.
3. Compare the plan and execution time again.

# Postmortem 007: Slow query (lab drill, 27 December 2026)
**Before:** Parallel Seq Scan, execution time 83.105 ms with about 1M rows.
**After:** Bitmap Index Scan on (customer, id DESC), execution time 0.532 ms.
**Open item:** the index was created by the drill script and is not yet managed as a migration.

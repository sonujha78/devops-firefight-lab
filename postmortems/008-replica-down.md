# Postmortem 008: Replica stopped (lab drill, 27 December 2026)
**Evidence:** slot inactive with 123 MB of WAL retained on db1; PostgresDown fired for db2.
**Fix:** started PostgreSQL on db2; the slot became active and retained WAL fell to 0 bytes.

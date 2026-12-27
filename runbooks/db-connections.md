# Runbook: Database connections exhausted
1. SHOW max_connections and group pg_stat_activity by user, state and query.
2. Terminate only the offending backends with pg_terminate_backend.
3. Prevention: a per-role connection limit and connection pooling.

# Runbook: Replica down
1. Check pg_replication_slots on the primary: active flag and retained WAL.
2. Start the replica and confirm the slot is active and the lag falls to zero.
3. If it cannot return soon, watch the primary disk; rebuild the replica if the slot is dropped.

# Runbook: Primary database failure
1. Fence the old primary so it cannot accept writes.
2. Promote the replica with SELECT pg_promote().
3. Point the app at the new primary and check /ready.
4. Rebuild the old primary as a replica, then take a new base backup.

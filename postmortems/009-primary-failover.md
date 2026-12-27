# Postmortem 009: Primary failover (lab drill, 27 December 2026)
**Action:** stopped db1, promoted db2, redeployed the app with pg_primary=db2.
**Result:** /ready succeeded 47 seconds after the drill started. db1 was rebuilt as a replica.
**Gap found:** backups and WAL archiving are configured only on db1, so none ran while db2 was primary.

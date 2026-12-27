# Postmortem 006: Connection exhaustion (lab drill, 27 December 2026)
**Evidence:** 96 active backends running pg_sleep with max_connections 100; /ready returned 503.
**Fix:** terminated those 96 backends; /ready returned 200.
**Change:** connection limit of 80 on orders_app. Applied, not yet re-tested under load.

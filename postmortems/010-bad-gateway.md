# Postmortem 010: 502 reached users (lab drill, 27 December 2026)
**Finding:** with one API stopped, a request through the load balancer returned 502.
**Cause:** HAProxy had not yet marked the server down and did not retry on a 502.
**Fix:** retry-on for safe requests. Retest (count and status): 30 200

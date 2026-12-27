# Postmortem 005: OOM kill on app2 (lab drill, 27 December 2026)

**Cause:** repeated calls to the leak endpoint.
**Evidence:** uvicorn killed at 656528 kB anon-rss; restart count 2; the memory
cgroup that hit its limit was the whole LXD server (768 MiB). The site stayed up.
**Change:** mem_limit 384m on the API container. Applied, not yet re-tested under a leak.

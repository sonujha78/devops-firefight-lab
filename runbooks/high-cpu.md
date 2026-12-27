# Runbook: High CPU

1. Run top on the server and note the busiest processes and their user.
2. Map the process to its container with docker top.
3. Stop the runaway process or restart the container, one app server at a time.
4. Prevention: CPU limits, a tuned alert, and profiling the code path.

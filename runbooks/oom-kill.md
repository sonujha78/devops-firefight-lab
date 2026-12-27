# Runbook: Memory leak and OOM kill

1. docker inspect -f '{{.RestartCount}}' orders-api-1 shows restarts.
2. On the host, dmesg | grep -i oom shows which cgroup hit its limit.
3. Restart limits the damage; the leak itself must be fixed in code.
4. Prevention: a container memory limit below the server limit, and memory alerts.

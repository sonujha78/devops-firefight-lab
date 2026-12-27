# Runbook: DNS failure
1. resolvectl query a name and resolvectl dns to see the configured server.
2. systemctl restart systemd-networkd systemd-resolved, then query again.

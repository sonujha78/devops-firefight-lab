# Runbook: DNS failure
1. resolvectl query a name and resolvectl dns to see the configured server.
2. networkctl reconfigure eth0 restores the DHCP settings.

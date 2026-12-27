# Postmortem 011: TLS, DNS, drift and secret drills (27 December 2026)
- TLS: a 1 day certificate failed the 7 day check; the role issued a new 90 day one.
- DNS: an unreachable resolver caused "Connection timed out".
- Drift: a hand edit (60s to 5s) was shown by --check --diff and reverted.
- Secret: gitleaks found 1 fake key on a local branch that was never pushed.
- DNS recovery: networkctl reconfigure did not restore resolution; restarting systemd-networkd and systemd-resolved did.

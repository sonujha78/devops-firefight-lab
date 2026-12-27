# Runbook: Leaked secret
1. Scan with gitleaks.
2. Rotate the secret first; deleting the commit does not make it safe.
3. Clean the history and review where the secret was used.

# Runbook: TLS certificate expiry
1. openssl x509 -noout -enddate -checkend 604800 shows whether it expires within 7 days.
2. Remove the old certificate and key, then run the haproxy role.
3. Open item: there is no automatic expiry alert yet.

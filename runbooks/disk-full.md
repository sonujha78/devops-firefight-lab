# Runbook: Disk full

**Symptom:** `df` shows high usage, writes fail, or `DiskAlmostFull` fires.

## Checks
1. `hostname` to confirm you are on the affected server.
2. `df -h /` and compare with `du -xsh /var /usr /opt /root /tmp`.
3. If `df` is much higher than `du`: `lsof -nP +aL1 /` lists deleted files still held open.

## Fix
Stop or restart the process that holds the file. Check `df -h /` again after a short wait,
because ZFS can release space with a delay.

## Prevention
Log rotation, journal size limits, and an alert before the disk is full.

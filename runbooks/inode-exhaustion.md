# Runbook: Inode exhaustion

**Symptom:** `No space left on device` while `df -h` shows free space.

## Checks
1. `df -i` shows IUse% at or near 100%.
2. Find the directory holding the most files.

## Fix
Delete the unneeded files with a narrow `find` pattern, then recheck `df -i`.

## Prevention
Scheduled cleanup of session and temporary files, and an inode alert.

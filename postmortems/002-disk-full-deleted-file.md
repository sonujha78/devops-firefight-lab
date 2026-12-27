# Postmortem 002: Disk filled by a deleted log file (lab drill, 27 December 2026)

**Impact:** root filesystem of `app1` reached 91%.

**Detection:** manual `df`. An alert screenshot was not captured.

**Evidence:** `df` showed 4.9G used, far more than the main directories added up to.
`lsof` showed `tail` holding `/var/log/orders-debug.log (deleted)`, 3635307520 bytes.

**Fix:** `systemctl stop loghog`. `df` still showed 91% right after, and 27% on a later check.

**What went wrong during response:** the first diagnosis commands were run on the laptop
instead of `app1`. Run `hostname` before investigating.

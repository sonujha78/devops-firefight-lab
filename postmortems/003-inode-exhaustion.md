# Postmortem 003: Inode exhaustion (lab drill, 27 December 2026)

**Setup:** a 50M tmpfs with 2000 inodes on `app1`, filled with empty files.

**Evidence:** `touch` failed with `No space left on device`; `df -h` showed 0% used
and `df -i` showed 100%.

**Fix:** deleted the session files; inode use fell to 1%.

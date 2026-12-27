# Postmortem 004: High CPU on app1 (lab drill, 27 December 2026)

**Evidence:** two python processes at about 82% and 73% CPU in top.
**Detection:** HighCPU alert fired.
**Resolution:** the processes end by themselves through a 360 second timeout.

# Postmortem 001: Deploy and rollback both failed

Blameless review of a lab incident, 27 December 2026 (times in UTC).

## Summary
Jenkins build #2 failed on `app1`. The rollback failed with the same error, so `app1`
stayed out of the load balancer. `app2` remained in rotation.

## Timeline
- 05:22 Build #2 fails at "Choose the release to run"; rollback fails too.
- 05:27 Build #3 succeeds after the fix and `app1` returns to the load balancer.
- 05:28 Build #4 (simulated bad release) fails on `app1` and rolls back successfully.

## Root cause
A regex backreference was written as `\\1` instead of `\1`. The task is shared by
deploy and rollback, and it had not been run before the pipeline used it.

## What we changed
- Fixed the backreference.
- Tested a successful deploy and a forced rollback.

## Lesson
A rollback path that has never been tested cannot be relied on.

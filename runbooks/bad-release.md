# Runbook: Bad release

**Symptom:** the Jenkins deploy job fails, or `/health` returns 500 after a release.

**Impact:** reduced capacity while one app server is out of the load balancer.

## Checks
1. Jenkins console output: which host and which task failed?
2. `curl -sk https://10.133.145.11/health` shows the version being served.
3. `ansible app -b -a "docker ps"` shows the running image and health state.

## Fix
The pipeline rolls back by itself. If rollback also fails:

    ansible-playbook playbooks/deploy.yml -e app_version=<last good tag>

## Prevention
Health check gate, `serial: 1`, and regular tests of the rollback path.

# DevOps Firefight Lab

A production-style DevOps lab on one Ubuntu machine: provision it, deploy to it, break it on purpose, then detect, fix and document each failure. No Kubernetes.

![Project overview](docs/project-overview.png)

> This is a learning lab, not a production system. Every number below comes from small drills on one machine.

## Why this project

Day-to-day DevOps work is less about installing tools and more about what happens when a release fails, a disk fills or a database dies. This lab practises those situations, so each one has a script or command, a runbook and a short postmortem.

## Stack

| Area | Tools |
| --- | --- |
| Infrastructure | Terraform, LXD (7 system containers) |
| Configuration | Ansible roles, Ansible Vault |
| Application | FastAPI, PostgreSQL 16, Redis |
| Traffic | HAProxy, Nginx, TLS (self-signed) |
| CI/CD | GitHub Actions, Trivy, GHCR, Jenkins |
| Observability | Prometheus, Alertmanager, Grafana, Loki, Alloy |

## Architecture

```mermaid
flowchart TD
    U[User] -->|HTTPS| LB[lb1: HAProxy]
    LB --> A1[app1: Nginx + API + Redis]
    LB --> A2[app2: Nginx + API]
    A1 --> P[(db1: primary)]
    A2 --> P
    A2 --> R[(Redis on app1)]
    P -->|streaming replication| S[(db2: replica)]
    M[mon1: Prometheus, Grafana, Loki] -.->|scrapes| LB & A1 & A2 & P & S
    C[ci1: Jenkins + Ansible] -.->|deploys| A1 & A2
```

## Delivery pipeline

```mermaid
flowchart LR
    Push --> Lint[ansible-lint + Terraform validate] --> Test[pytest] --> Build --> Scan[Trivy] --> GHCR
    GHCR --> J[Jenkins job] --> D{Healthy?}
    D -->|yes| Next[Next server]
    D -->|no| RB[Roll back and stop]
```

## Step by step: what was built and why

| Step | What | Why |
| --- | --- | --- |
| 1 | Terraform creates seven servers with fixed IPs and limits | Repeatable infrastructure |
| 2 | `common` and `hardening` roles | Same baseline everywhere: SSH, firewall, updates |
| 3 | PostgreSQL primary and replica, Redis | Something stateful that can fail |
| 4 | Orders API with tests and Dockerfile | A service with hooks for failure drills |
| 5 | Nginx, HAProxy, TLS | Survive the loss of one app server |
| 6 | CI with image scanning | Block known fixable HIGH and CRITICAL issues |
| 7 | Jenkins rolling deploy with rollback | A bad release should not take the site down |
| 8 | Metrics, logs, alert rules | See failures |
| 9 | Base backups and WAL archiving | Recover deleted data to a point in time |
| 10 | Incident drills | Practise diagnosis and response |

## Incidents practised

| Incident | What was observed | Notes |
| --- | --- | --- |
| Bad release | Rolled back automatically | [postmortem](postmortems/001-rollback-path-failed.md) |
| Disk full | `df` 91%; a deleted 3.6 GB file held by `tail` | [postmortem](postmortems/002-disk-full-deleted-file.md) |
| Inode exhaustion | 0% space used, 100% inodes | [postmortem](postmortems/003-inode-exhaustion.md) |
| High CPU | Alert fired | [postmortem](postmortems/004-high-cpu.md) |
| OOM kill | API killed and restarted | [postmortem](postmortems/005-oom-kill.md) |
| Connection exhaustion | 96 stuck backends, `/ready` 503 | [postmortem](postmortems/006-db-connections.md) |
| Slow query | 83.1 ms to 0.53 ms with an index | [postmortem](postmortems/007-slow-query.md) |
| Replica down | 123 MB of WAL retained | [postmortem](postmortems/008-replica-down.md) |
| Primary failover | Ready again after 47 s | [postmortem](postmortems/009-primary-failover.md) |
| 502 Bad Gateway | Reached users; retry added, 30/30 OK | [postmortem](postmortems/010-bad-gateway.md) |
| TLS, DNS, drift, leaked secret | Detected and reverted | [postmortem](postmortems/011-ops-drills.md) |
| Data deletion | 500/500 rows recovered, 2 s restore | `chaos/pitr-drill.sh` |

## Screenshots

**Repository**
![Repository](docs/screenshots/01-repository.png)

**Trivy blocked a vulnerable dependency**
![Trivy](docs/screenshots/02-trivy-blocks-cve.png)

**Public image package**
![Package](docs/screenshots/03-public-package.png)

**CI history, including failures**
![Actions](docs/screenshots/04-actions-history.png)

**A lint failure caused by missing collections**
![Lint failure](docs/screenshots/06-ci-lint-failure.png)

**Jenkins: build 3 deployed, build 4 was the simulated bad release**
![Jenkins](docs/screenshots/05-jenkins-deploy-and-rollback.png)

**Grafana**
![Grafana overview](docs/screenshots/07-grafana-overview.png)
![Grafana details](docs/screenshots/08-grafana-details.png)

## Running it

A full rebuild from a fresh clone has not been tested yet. Needs Ubuntu, about 16 GB RAM, LXD, Terraform and Ansible.

1. `sudo lxd init --auto --storage-backend=zfs --storage-create-loop=25`
2. Create the key: `ssh-keygen -t ed25519 -f ~/.ssh/lab_ed25519 -N ""`
3. The code expects the subnet `10.133.145.0/24`. Set `lxdbr0` to it, or change the addresses in the code.
4. If Docker runs on the host, allow `lxdbr0` in the `DOCKER-USER` iptables chain (both directions).
5. `cd terraform && terraform init && terraform apply`
6. In `ansible/`, create your own `.vault_pass` and re-create `inventories/lab/group_vars/all/vault.yml` with `vault_replication_password`, `vault_app_db_password` and `vault_redis_password`.
7. `ansible-galaxy collection install -r requirements.yml`
8. `ansible-playbook playbooks/site.yml -e postgres_rebuild_replica=true` (the flag wipes and clones the replica)

Jenkins job setup, its two credentials and the Grafana dashboard (ID 1860) are manual.

**Cleanup:** `terraform destroy` inside `terraform/`.

## Known limits and next steps

- `lb1`, Redis and monitoring are single points of failure.
- Backups stay on the database server and are configured only on `db1`.
- Alerts are not sent anywhere; Alertmanager has an empty receiver.
- The connection limit and container memory limit were not re-tested under load.
- The slow-query index is created by the drill script, not by a migration.
- Secret scanning is not yet part of CI.
- No certificate expiry alert.

## License

MIT

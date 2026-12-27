#!/bin/bash
# Lab only: deletes rows on db1 and recovers them
lxc exec db1 -- su - postgres -c 'bash -s' << 'DRILL'
set -euo pipefail
q() { psql -d orders -Atc "$1"; }
count="SELECT count(*) FROM orders WHERE customer='drill'"

q "DELETE FROM orders WHERE customer='drill'" >/dev/null
pg-backup
q "INSERT INTO orders (customer, amount) SELECT 'drill', g FROM generate_series(1,500) g" >/dev/null
echo "rows before: $(q "$count")"
sleep 2
target=$(q "SELECT now()")
sleep 2
q "DELETE FROM orders WHERE customer='drill'" >/dev/null
echo "rows after delete: $(q "$count")   target: $target"
q "SELECT pg_switch_wal()" >/dev/null
sleep 5

start=$(date +%s)
pg-restore-pitr "$target"
psql -h /tmp -p 5433 -d orders -c "\copy (SELECT * FROM orders WHERE customer='drill') TO STDOUT" \
  | psql -d orders -c "\copy orders FROM STDIN"
echo "rows recovered: $(q "$count")"
echo "RTO seconds: $(( $(date +%s) - start ))"
/usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/postgresql/restore stop
rm -rf /var/lib/postgresql/restore
DRILL

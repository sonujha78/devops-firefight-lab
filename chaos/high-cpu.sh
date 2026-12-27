#!/bin/bash
# Lab only: two runaway processes for 6 minutes
for i in 1 2; do
  lxc exec app1 -- docker exec -d orders-api-1 timeout 360 python -c "while True: pass"
done

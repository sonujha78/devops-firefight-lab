#!/bin/bash
# Lab only: fills app1, then deletes a log that is still held open
lxc exec app1 -- bash -c '
  size=$(df -k --output=avail,size / | tail -n 1 | awk "{print int(\$1 - \$2 * 0.10)}")
  head -c ${size}K /dev/urandom > /var/log/orders-debug.log
  systemd-run --unit=loghog tail -f /var/log/orders-debug.log
  sleep 3
  rm /var/log/orders-debug.log
  df -h /'

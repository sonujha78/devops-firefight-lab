#!/bin/bash
# Lab only: uses up all inodes on a small tmpfs in app1
lxc exec app1 -- bash -c 'mkdir -p /mnt/sessions
  mount -t tmpfs -o size=50M,nr_inodes=2000 tmpfs /mnt/sessions
  for i in $(seq 1 2100); do touch /mnt/sessions/s$i 2>/dev/null; done
  df -h /mnt/sessions; df -i /mnt/sessions'

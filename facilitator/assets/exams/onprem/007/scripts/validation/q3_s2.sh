#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k exec visitor -- wget -T 5 -qO- --header='Host: orders.lab.test' http://traefik.kube-system.svc.cluster.local | grep -i 'Welcome to nginx'
k exec visitor -- sh -c 'wget -T 3 -O- http://api:8080 2>&1 | grep -i "timed out"'

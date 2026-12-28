#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
./lab b ip route | grep -q '^10.10.1.0/24 via 10.10.2.1 dev eth0'
./lab b ip route | grep -q '^default via 10.10.2.1 dev eth0'
probe a 10.10.2.20:8080 checkout-ok
probe b 10.10.1.10:8080 client-ok

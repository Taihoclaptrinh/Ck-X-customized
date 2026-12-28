#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
report guest8080=timeout a9090=timeout r9090=ok
for p in 8080 9090; do probe r 10.10.2.20:$p checkout-ok; done
probe a 10.10.2.20:8080 checkout-ok
blocked guest 10.10.2.20:8080
blocked a 10.10.2.20:9090

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
report before=192.168.1.19 origin=192.168.1.20 final=192.168.1.20
for host in 192.168.1.20 192.168.1.53; do
    ./lab a dig +short +time=1 +tries=1 @"$host" cache.shop.test | grep -Fxq 192.168.1.20
done

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
./lab kill -0 "$(cat writer.pid)"
./lab grep -Fxq reopened disk/checkout.log
./lab df -B1 --output=used disk | awk 'NR==2 {exit !($1<1048576)}'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
read -r p w z <tree
[[ $(cat flush) == "$w 10 TERM" ]]
./lab kill -0 "$p"

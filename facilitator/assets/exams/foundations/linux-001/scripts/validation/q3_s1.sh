#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
read -r p w z <tree
./lab kill -0 "$p"
./lab test ! -e "/proc/$z"
./lab test ! -e "/proc/$w"
[[ $(cat orphan) == 1 ]]

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
read -r p w z <tree
report parent="$p" worker="$w" zombie="$z"

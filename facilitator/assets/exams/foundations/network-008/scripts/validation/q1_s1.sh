#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
report local=OUTPUT transit=FORWARD policy=DROP

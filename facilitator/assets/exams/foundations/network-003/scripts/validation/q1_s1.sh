#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
report out=10.10.1.1 back=10.10.2.254 prefix=10.10.1.0/24

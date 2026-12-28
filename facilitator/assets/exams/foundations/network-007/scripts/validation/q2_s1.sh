#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
report first=trust second=hostname phase=tls

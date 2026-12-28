#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
report src=198.51.100.10 dst=198.51.100.1:8080 backend=10.20.0.20:80

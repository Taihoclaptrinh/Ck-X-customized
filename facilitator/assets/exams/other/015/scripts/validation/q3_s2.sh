#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n companions "$@"; }
k wait --for=condition=Complete job/report --timeout=10s
k logs job/report -c app | grep -Fx report-ok

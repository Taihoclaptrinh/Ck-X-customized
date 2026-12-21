#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n queue "$@"; }
k exec redis -- redis-cli LLEN orders | grep -Fx 0
k get deploy consumer -o json | jq -e '.spec.replicas==0 and (.status.replicas // 0)==0'

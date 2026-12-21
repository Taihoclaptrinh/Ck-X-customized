#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n metrics "$@"; }
k get --raw /api/v1/namespaces/metrics/services/prom:http/proxy/api/v1/rules | jq -e '.data.groups[].rules[] | select(.name=="CollectorDown" and .duration==30 and .health=="ok" and (.query|contains("collector") and contains("== 0") and contains("up")))'

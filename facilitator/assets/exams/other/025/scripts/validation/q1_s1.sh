#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pressure "$@"; }
k get deploy worker -o json | jq -e '.spec.template.spec.containers[0].resources | .requests.memory=="64Mi" and .limits.memory=="128Mi"'

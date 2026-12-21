#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n scale "$@"; }
k get deploy api -o json | jq -e '.spec.template.spec.containers[0].resources | .requests.cpu=="200m" and .limits.cpu=="500m" and .limits.memory=="128Mi" and .requests.memory=="32Mi"'

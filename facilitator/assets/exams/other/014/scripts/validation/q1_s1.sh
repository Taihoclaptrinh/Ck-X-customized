#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sandbox "$@"; }
kubectl -n sandbox run demo --image=nginx:1.27-alpine --dry-run=server -o json | jq -e '.spec.containers[0].resources | .requests.cpu=="100m" and .requests.memory=="64Mi" and .limits.cpu=="500m" and .limits.memory=="256Mi"'

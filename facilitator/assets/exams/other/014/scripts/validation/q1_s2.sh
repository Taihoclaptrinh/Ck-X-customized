#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sandbox "$@"; }
k get limitrange defaults -o json | jq -e 'any(.spec.limits[]; .type=="Container" and .max.cpu=="1" and .max.memory=="512Mi")'
if msg=$(kubectl -n sandbox run over --image=nginx:1.27-alpine --dry-run=server --overrides='{"spec":{"containers":[{"name":"over","image":"nginx:1.27-alpine","resources":{"requests":{"cpu":"1500m"},"limits":{"cpu":"1500m"}}}]}}' 2>&1); then exit 1; fi
grep -Fi 'maximum cpu' <<< "$msg"

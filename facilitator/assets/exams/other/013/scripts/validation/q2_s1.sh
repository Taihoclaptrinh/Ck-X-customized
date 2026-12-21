#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n ops "$@"; }
for ns in live stage; do
  kubectl -n "$ns" get rolebinding rollout-view -o json | jq -e '.roleRef.kind=="ClusterRole" and .roleRef.name=="rollout-view" and any(.subjects[]; .kind=="ServiceAccount" and .name=="pipeline" and .namespace=="ops")'
done

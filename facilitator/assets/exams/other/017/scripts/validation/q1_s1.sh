#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n mesh "$@"; }
for app in checkout audit billing; do
  k rollout status deploy/"$app" --timeout=8s
  k get pods -l app="$app" -o json | jq -e 'any(.items[]; .metadata.deletionTimestamp==null and any(.status.containerStatuses[]; .name=="istio-proxy" and .ready))'
done

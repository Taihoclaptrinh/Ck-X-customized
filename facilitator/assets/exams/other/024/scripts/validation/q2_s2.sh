#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n release "$@"; }
k rollout status deploy/site --timeout=6s
k get deploy site -o json | jq -e '.status.readyReplicas==3'

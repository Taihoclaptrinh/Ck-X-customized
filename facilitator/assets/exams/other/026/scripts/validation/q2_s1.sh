#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n priority "$@"; }
k get pod waiting -o json | jq -e '.spec.priorityClassName=="queued" and .spec.containers[0].ports[0].hostPort==18081 and .status.phase=="Pending"'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n priority "$@"; }
k get priorityclass queued -o json | jq -e '.value==-50 and .preemptionPolicy=="Never" and .globalDefault!=true'

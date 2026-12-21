#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n priority "$@"; }
k get priorityclass urgent -o json | jq -e '.value==-10 and .preemptionPolicy=="PreemptLowerPriority" and .globalDefault!=true'

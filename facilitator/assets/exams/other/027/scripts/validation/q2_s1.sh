#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sizing "$@"; }
k get vpa web -o json | jq -e 'any(.spec.resourcePolicy.containerPolicies[];.containerName=="*" and .controlledValues=="RequestsOnly" and .minAllowed.cpu=="25m" and .minAllowed.memory=="64Mi")'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sizing "$@"; }
k get vpa web -o json | jq -e 'any(.spec.resourcePolicy.containerPolicies[];.containerName=="*" and .maxAllowed.cpu=="200m" and .maxAllowed.memory=="192Mi")'

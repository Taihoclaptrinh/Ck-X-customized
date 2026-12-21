#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n scale "$@"; }
test -z "$(k get pod load --ignore-not-found -o name)"
k get deploy api -o json | jq -e '.spec.replicas==1 and .status.readyReplicas==1'
k get hpa api -o json | jq -e '.status.desiredReplicas==1 and .status.currentReplicas==1'

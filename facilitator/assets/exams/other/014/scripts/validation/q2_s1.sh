#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sandbox "$@"; }
kubectl -n budget get quota budget -o json | jq -e '.spec.hard.pods=="4" and .spec.hard["requests.cpu"]=="1" and .spec.hard["requests.memory"]=="1Gi" and .status.used["requests.cpu"]=="900m"'
kubectl -n budget get pod worker -o json | jq -e '.spec.containers[0].resources.requests | .cpu=="500m" and .memory=="128Mi"'
kubectl -n budget get pod baseline -o json | jq -e '.spec.containers[0].resources.requests | .cpu=="400m" and .memory=="128Mi"'

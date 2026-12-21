#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n packets "$@"; }
nodes=$(kubectl get nodes -o json | jq '[.items[].metadata.name]|sort')
k get endpointslice -l kubernetes.io/service-name=edge -o json | jq -e --argjson names "$nodes" '[.items[].endpoints[]|select(.conditions.ready)|.nodeName]|unique==$names'

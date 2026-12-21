#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n queue "$@"; }
k get scaledobject orders -o json | jq -e 'any(.status.conditions[];.type=="Ready" and .status=="True")'
k get hpa keda-hpa-orders -o json | jq -e '.spec.scaleTargetRef.name=="consumer"'

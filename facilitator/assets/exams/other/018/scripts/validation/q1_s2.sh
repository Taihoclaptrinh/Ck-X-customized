#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n scale "$@"; }
k get hpa api -o json | jq -e 'any(.status.conditions[];.type=="ScalingActive" and .status=="True") and any(.status.currentMetrics[];.resource.name=="cpu" and .resource.current.averageUtilization!=null)'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n scale "$@"; }
k get hpa api -o json | jq -e '.spec.behavior.scaleDown | .stabilizationWindowSeconds==60 and .selectPolicy!="Disabled" and (.policies|length==1) and any(.policies[];.type=="Pods" and .value==1 and .periodSeconds==30)'

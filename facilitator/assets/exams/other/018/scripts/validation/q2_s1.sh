#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n scale "$@"; }
k get hpa api -o json | jq -e '.spec | .scaleTargetRef.kind=="Deployment" and .scaleTargetRef.name=="api" and .minReplicas==1 and .maxReplicas==3 and any(.metrics[];.resource.name=="cpu" and .resource.target.averageUtilization==50)'

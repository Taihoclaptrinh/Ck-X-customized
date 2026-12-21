#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n release "$@"; }
k get deploy site -o json | jq -e '.spec | .replicas==3 and .minReadySeconds==5 and .strategy.rollingUpdate=={"maxSurge":1,"maxUnavailable":0} and (.template.spec.containers[0]|.image=="nginx:1.28-alpine" and .readinessProbe.httpGet.path=="/" and .readinessProbe.httpGet.port==80)'

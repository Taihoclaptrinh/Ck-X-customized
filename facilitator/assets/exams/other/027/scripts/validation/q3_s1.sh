#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sizing "$@"; }
k get deploy web -o json | jq -e '.spec.template.spec.containers[0].resources | .requests=={"cpu":"100m","memory":"128Mi"} and .limits=={"cpu":"500m","memory":"320Mi"}'

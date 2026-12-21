#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sizing "$@"; }
k rollout status deploy/web --timeout=8s
k get pods -l app=web -o json | jq -e 'any(.items[];.spec.containers[0].resources.requests.cpu=="100m" and any(.status.conditions[];.type=="Ready" and .status=="True"))'

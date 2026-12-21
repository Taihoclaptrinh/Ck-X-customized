#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n argocd "$@"; }
k get application cart -o json | jq -e '.spec.syncPolicy.automated | .selfHeal and .prune and .enabled!=false'

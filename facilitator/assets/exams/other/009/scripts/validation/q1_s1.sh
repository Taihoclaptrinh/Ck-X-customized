#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n argocd "$@"; }
k get appproject storefront -o json | jq -e '.spec | .sourceRepos==["https://github.com/argoproj/argocd-example-apps.git"] and (.destinations==[{"namespace":"shop","server":"https://kubernetes.default.svc"}])'

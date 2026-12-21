#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n ops "$@"; }
can() { kubectl auth can-i --as=system:serviceaccount:ops:reader --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n live "$@"; }
[[ "$(can get configmaps/internal-settings)" == no ]]
[[ "$(can list configmaps)" == no ]]
[[ "$(can watch configmaps)" == no ]]
[[ "$(can update configmaps/public-settings)" == no ]]
[[ "$(can patch configmaps/public-settings)" == no ]]
[[ "$(can get secrets)" == no ]]

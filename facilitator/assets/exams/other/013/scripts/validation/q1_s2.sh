#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n ops "$@"; }
can() { kubectl auth can-i --as=system:serviceaccount:ops:triage --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n live "$@"; }
[[ "$(can list pods --subresource=log)" == no ]]
[[ "$(can get secrets)" == no ]]
[[ "$(can list secrets)" == no ]]
[[ "$(can create pods)" == no ]]
[[ "$(can delete pods)" == no ]]
[[ "$(can patch pods)" == no ]]
[[ "$(can create pods --subresource=exec)" == no ]]
can() { kubectl auth can-i --as=system:serviceaccount:ops:triage --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n stage "$@"; }
[[ "$(can get pods)" == no ]]
[[ "$(can list pods)" == no ]]

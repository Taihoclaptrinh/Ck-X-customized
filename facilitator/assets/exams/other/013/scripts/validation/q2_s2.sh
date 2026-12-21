#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n ops "$@"; }
can() { kubectl auth can-i --as=system:serviceaccount:ops:pipeline --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n live "$@"; }
can get deployments.apps
can list deployments.apps
can watch deployments.apps
[[ "$(can patch deployments.apps)" == no ]]
[[ "$(can update deployments.apps --subresource=scale)" == no ]]
[[ "$(can get secrets)" == no ]]
can() { kubectl auth can-i --as=system:serviceaccount:ops:pipeline --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n stage "$@"; }
can get deployments.apps
can list deployments.apps
can watch deployments.apps
[[ "$(can patch deployments.apps)" == no ]]
[[ "$(can update deployments.apps --subresource=scale)" == no ]]
[[ "$(can get secrets)" == no ]]
can() { kubectl auth can-i --as=system:serviceaccount:ops:pipeline --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n ops "$@"; }
[[ "$(can list deployments.apps)" == no ]]

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n ops "$@"; }
kubectl -n live get role legacy
kubectl -n live get cm public-settings internal-settings
can() { kubectl auth can-i --as=system:serviceaccount:ops:reader --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n live "$@"; }
can get configmaps/public-settings

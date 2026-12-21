#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n control "$@"; }
[[ $(k auth can-i delete pods --as=system:serviceaccount:control:observer) == no ]]
[[ $(k auth can-i get secrets --as=system:serviceaccount:control:observer) == no ]]

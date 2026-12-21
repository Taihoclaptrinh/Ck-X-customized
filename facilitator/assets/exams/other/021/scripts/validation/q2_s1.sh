#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n control "$@"; }
for verb in get list watch; do k auth can-i "$verb" pods --as=system:serviceaccount:control:observer; done

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n plumbing "$@"; }
test "$(k get cm runtime -o jsonpath='{.data.uid}')" = "$(k get pod sample -o jsonpath='{.metadata.uid}')"

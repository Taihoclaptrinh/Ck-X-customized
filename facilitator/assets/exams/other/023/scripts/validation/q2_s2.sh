#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n plumbing "$@"; }
test "$(k get cm network -o jsonpath='{.data.ip}')" = "$(k get pod sample -o jsonpath='{.status.podIP}')"

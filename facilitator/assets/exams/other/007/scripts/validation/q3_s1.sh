#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n orders "$@"; }
k get cm ship -o json | jq -e '.data["fluent.conf"] | contains("host sink") and contains("@type file") and contains("16m") and contains("exponential_backoff")'

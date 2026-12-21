#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n orders "$@"; }
k get cm filter -o json | jq -e '.data["fluent.conf"] | contains("@type grep") and contains("key level")'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n proxy "$@"; }
k get cm edge -o json | jq -e '.data["envoy.yaml"] | contains("STRICT_DNS") and contains("5678")'

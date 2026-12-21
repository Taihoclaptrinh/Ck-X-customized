#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n proxy "$@"; }
k get cm edge -o json | jq -e '.data["envoy.yaml"] | contains("connect-failure") and test("num_retries\\s*:\\s*1\\b") and test("\\btimeout\\s*:\\s*2s\\b")'

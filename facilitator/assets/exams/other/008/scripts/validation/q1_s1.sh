#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n metrics "$@"; }
k get cm collector -o json | jq -e '.data["otel.yml"] | contains("prom:9090")'

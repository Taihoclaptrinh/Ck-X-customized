#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n dataplane "$@"; }
k get cm nat -o json | jq -e '.data["client"]=="198.51.100.4" and .data["source"]=="192.0.2.11"'

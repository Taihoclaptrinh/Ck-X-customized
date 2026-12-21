#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n dataplane "$@"; }
k get cm nat -o json | jq -e '.data["target"]=="10.42.1.9:8080" and .data["mode"]=="BOTH"'

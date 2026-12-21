#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n control "$@"; }
k get cm cache -o json | jq -e '.data["code"]=="410" and .data["action"]=="LIST"'

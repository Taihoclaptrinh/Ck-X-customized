#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pressure "$@"; }
k get cm cpu -o json | jq -e '.data["percent"]=="25"'

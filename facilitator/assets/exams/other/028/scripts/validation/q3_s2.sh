#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n queue "$@"; }
k get scaledobject orders -o json | jq -e 'any(.status.conditions[];.type=="Active" and .status=="False") and any(.status.conditions[];.type=="Ready" and .status=="True")'

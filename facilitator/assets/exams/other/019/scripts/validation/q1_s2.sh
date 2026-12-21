#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n placement "$@"; }
k rollout status deploy/cache --timeout=8s
k get pods -l app=cache -o json | jq -e '[.items[] | select(.metadata.deletionTimestamp==null and any(.status.conditions[];.type=="Ready" and .status=="True")) | .spec.nodeName] | group_by(.) | map(length) | sort == [1,1,1]'

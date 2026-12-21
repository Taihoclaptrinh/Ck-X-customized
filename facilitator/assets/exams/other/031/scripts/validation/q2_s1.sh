#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n discovery "$@"; }
k get svc peers -o json | jq -e '.spec.clusterIP=="None" and .spec.selector.app=="shard" and any(.spec.ports[];.name=="http" and .port==80)'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n queue "$@"; }
uid=$(k get deploy consumer -o jsonpath='{.metadata.uid}')
k get cm evidence -o json | jq -e --arg id "$uid" '.data["peak.json"]|fromjson|.metadata.uid==$id and .status.readyReplicas==3'

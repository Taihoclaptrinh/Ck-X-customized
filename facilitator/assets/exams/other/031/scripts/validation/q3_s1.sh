#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n discovery "$@"; }
k get pod shard-0 -o json | jq -e --arg old "$(cat /tmp/exam/uid)" '.metadata.uid!=$old and any(.metadata.ownerReferences[];.kind=="StatefulSet" and .name=="shard")'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n recovery "$@"; }
k get pod restored -o json | jq -e '.spec as $s | any($s.volumes[]; .persistentVolumeClaim.claimName=="restored" and (.name as $v | any($s.containers[].volumeMounts[]; .name==$v and .mountPath=="/data")))'
k exec restored -- cat /data/version | grep -Fx v1
k get pod ledger -o json | jq -e '.spec as $s | any($s.volumes[]; .persistentVolumeClaim.claimName=="ledger" and (.name as $v | any($s.containers[].volumeMounts[]; .name==$v and .mountPath=="/data")))'
k exec ledger -- cat /data/version | grep -Fx v2

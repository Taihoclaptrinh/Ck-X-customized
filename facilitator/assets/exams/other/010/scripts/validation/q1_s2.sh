#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n recovery "$@"; }
k get pvc ledger -o json | jq -e '.status.phase=="Bound" and .spec.storageClassName=="local-csi" and .spec.resources.requests.storage=="1Gi" and .spec.accessModes==["ReadWriteOnce"]'
k get pod ledger -o json | jq -e '.spec as $s | any($s.volumes[]; .persistentVolumeClaim.claimName=="ledger" and (.name as $v | any($s.containers[].volumeMounts[]; .name==$v and .mountPath=="/data")))'
k exec ledger -- cat /data/version | grep -Ex 'v1|v2'

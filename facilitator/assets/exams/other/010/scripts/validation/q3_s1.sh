#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n recovery "$@"; }
k get pvc restored -o json | jq -e '.status.phase=="Bound" and .spec.storageClassName=="local-csi" and .spec.resources.requests.storage=="1Gi" and .spec.dataSource.name=="before" and .spec.dataSource.kind=="VolumeSnapshot"'

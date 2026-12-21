#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n recovery "$@"; }
k get volumesnapshot before -o json | jq -e '.spec.source.persistentVolumeClaimName=="ledger" and .spec.volumeSnapshotClassName=="csi-hostpath-snapclass"'

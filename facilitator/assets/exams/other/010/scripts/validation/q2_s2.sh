#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n recovery "$@"; }
k get volumesnapshot before -o json | jq -e '.status | .readyToUse and (.boundVolumeSnapshotContentName|length>0)'

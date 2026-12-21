#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n recovery "$@"; }
k get sc local-csi -o json | jq -e '.provisioner=="hostpath.csi.k8s.io" and .volumeBindingMode=="WaitForFirstConsumer" and .reclaimPolicy=="Retain"'

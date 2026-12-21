#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n companions "$@"; }
k get pod page -o json | jq -e 'any(.spec.initContainers[]; .name=="helper" and .restartPolicy=="Always") and any(.status.initContainerStatuses[]; .name=="helper" and .ready)'

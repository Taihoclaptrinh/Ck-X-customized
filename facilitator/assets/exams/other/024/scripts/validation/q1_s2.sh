#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n release "$@"; }
k get pdb site -o json | jq -e '.status.expectedPods==3 and .status.currentHealthy==3 and .status.disruptionsAllowed==1'

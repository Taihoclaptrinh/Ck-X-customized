#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n release "$@"; }
k get pdb site -o json | jq -e '.spec.minAvailable==2 and .spec.selector.matchLabels.app=="site"'

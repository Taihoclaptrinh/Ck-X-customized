#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n mesh "$@"; }
k get peerauthentication billing -o json | jq -e '.spec.selector.matchLabels=={"app":"billing"} and .spec.mtls.mode=="STRICT"'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
kubectl -n backend get referencegrant allow-stable -o json | jq -e '.spec | .from==[{"group":"gateway.networking.k8s.io","kind":"HTTPRoute","namespace":"shop"}] and .to==[{"group":"","kind":"Service","name":"stable"}]'

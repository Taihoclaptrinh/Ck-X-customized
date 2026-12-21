#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n owners "$@"; }
k get rs "$(cat /tmp/exam/keep)" -o json | jq -e '.spec.replicas==2 and .status.readyReplicas==2'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n queue "$@"; }
k get events -o json | jq -e 'any(.items[];.involvedObject.name=="keda-hpa-orders" and .reason=="SuccessfulRescale" and (.message|contains("New size: 3")))'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n scale "$@"; }
k get events --field-selector involvedObject.kind=HorizontalPodAutoscaler,involvedObject.name=api -o json | jq -e 'any(.items[];.reason=="SuccessfulRescale" and (.message|test("New size: [2-3]")))'

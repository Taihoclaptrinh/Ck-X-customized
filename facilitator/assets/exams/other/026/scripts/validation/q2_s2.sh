#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n priority "$@"; }
k get cm queue -o json | jq -e '.data["reason"]=="Unschedulable"'
k get pod waiting -o json | jq -e 'any(.status.conditions[];.reason=="Unschedulable" and (.message|contains("ports")))'

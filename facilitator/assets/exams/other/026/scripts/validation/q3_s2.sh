#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n priority "$@"; }
left=$(k get pod low --ignore-not-found -o name)
test -z "$left"
k get events -o json | jq -e 'any(.items[];(.involvedObject.name=="low" and .reason=="Preempted") or (.involvedObject.name=="urgent" and .reason=="Preempting"))'

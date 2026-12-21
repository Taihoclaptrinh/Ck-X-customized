#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n owners "$@"; }
left=$(k get deploy keep --ignore-not-found -o name)
test -z "$left"
k get rs "$(cat /tmp/exam/keep)" -o json | jq -e '(.metadata.ownerReferences // []|length)==0'

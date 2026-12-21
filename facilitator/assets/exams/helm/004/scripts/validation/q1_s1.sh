#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
history=$(helm history checkout -n shop -o json)
rev=$(jq -er '[.[]|select(.status=="failed")]|last.revision' <<< "$history")
helm get values checkout --revision "$rev" -n shop -o json | jq -e '.probe=="/bad-health"'
jq -e --argjson rev "$rev" 'any(.[]; (.revision|tonumber)>$rev and (.description|ascii_downcase|contains("rollback")))' <<< "$history"

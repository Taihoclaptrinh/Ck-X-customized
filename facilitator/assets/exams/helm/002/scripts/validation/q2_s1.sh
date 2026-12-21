#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
render() {
  local n=$1 stage=$2
  shift 2
  manifest=$(helm template check web "$@")
  grep -Eq "^  replicas: $n$" <<< "$manifest"
  grep -A1 'name: STAGE' <<< "$manifest" | tr -d "\"'" | grep -Eq "value: $stage$"
}
render 1 dev
render 3 prod -f prod.yaml
render 2 prod -f prod.yaml --set replicas=2

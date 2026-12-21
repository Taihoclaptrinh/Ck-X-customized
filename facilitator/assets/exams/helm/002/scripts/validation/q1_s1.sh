#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
test -s web/values.schema.json
helm lint web --strict
for value in replicas=0 replicas=5 replicas=1.5 stage=qa replicas=null stage=null; do
  if helm template check web --set "$value"; then exit 1; fi
done
if helm template check web --set-string replicas=2; then exit 1; fi
helm template check web --set replicas=4,stage=prod

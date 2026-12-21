#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
plain=$(helm template demo web)
if grep -q 'kind: PodDisruptionBudget' <<< "$plain"; then exit 1; fi
prod=$(helm template demo web -f prod.yaml)
grep -q 'kind: PodDisruptionBudget' <<< "$prod"
grep -q 'team: platform' <<< "$prod"
grep -q 'minAvailable: 1' <<< "$prod"
helm template demo web -f prod.yaml --set global.team=sre | grep 'team: sre'
off=$(helm template demo web -f prod.yaml --set guard.enabled=false)
if grep -q 'kind: PodDisruptionBudget' <<< "$off"; then exit 1; fi

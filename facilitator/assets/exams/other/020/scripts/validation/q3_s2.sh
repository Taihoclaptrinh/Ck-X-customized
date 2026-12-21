#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n services "$@"; }
kubectl -n clients exec guest -- curl -fsS --connect-timeout 2 --max-time 4 http://other.services.svc.cluster.local:5678 | grep -Fx other
kubectl -n clients wait --for=condition=Ready pod/front --timeout=5s
rc=0
kubectl -n clients exec front -- curl -fsS --connect-timeout 2 --max-time 4 http://other.services.svc.cluster.local:5678 || rc=$?
[[ "$rc" == 28 || "$rc" == 7 ]]

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n services "$@"; }
kubectl -n clients wait --for=condition=Ready pod/guest --timeout=5s
rc=0
kubectl -n clients exec guest -- curl -fsS --connect-timeout 2 --max-time 4 http://api.services.svc.cluster.local:5678 || rc=$?
[[ "$rc" == 28 || "$rc" == 7 ]]
kubectl -n services wait --for=condition=Ready pod/impostor --timeout=5s
rc=0
kubectl -n services exec impostor -- curl -fsS --connect-timeout 2 --max-time 4 http://api.services.svc.cluster.local:5678 || rc=$?
[[ "$rc" == 28 || "$rc" == 7 ]]

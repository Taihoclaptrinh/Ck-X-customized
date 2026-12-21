#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n mesh "$@"; }
k exec deployment/checkout -c checkout -- curl -sS --max-time 6 -o /dev/null -w '%{http_code}' -X GET http://billing:5678/pay | grep -Fx 200
k wait --for=condition=Ready pod/plain --timeout=5s
rc=0
k exec plain -- curl -sS --max-time 6 http://billing:5678/pay || rc=$?
[[ "$rc" == 52 || "$rc" == 56 ]]

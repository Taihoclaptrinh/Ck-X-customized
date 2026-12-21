#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n mesh "$@"; }
k exec deployment/checkout -c checkout -- curl -sS --max-time 6 -o /dev/null -w '%{http_code}' -X GET http://billing:5678/pay | grep -Fx 200

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n mesh "$@"; }
k get authorizationpolicy billing -o json | jq -e '.spec.selector.matchLabels=={"app":"billing"} and any(.spec.rules[].from[].source.principals[];.=="cluster.local/ns/mesh/sa/checkout")'
k exec deployment/checkout -c checkout -- curl -sS --max-time 6 -o /dev/null -w '%{http_code}' -X GET http://billing:5678/pay | grep -Fx 200

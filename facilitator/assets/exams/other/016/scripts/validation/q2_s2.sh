#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n proxy "$@"; }
k exec probe -- curl -sS --max-time 6 -o /dev/null -w '%{http_code}' -H 'Host: catalog.test' http://edge:8080/items/private | grep -Fx 404
k exec probe -- curl -sS --max-time 6 -o /dev/null -w '%{http_code}' -H 'Host: catalog.test' http://edge:8080/admin | grep -Fx 404

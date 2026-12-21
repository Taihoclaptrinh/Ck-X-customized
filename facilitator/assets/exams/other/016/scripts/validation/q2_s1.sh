#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n proxy "$@"; }
k exec probe -- curl -sS --max-time 6 -f -H 'Host: catalog.test' http://edge:8080/items | grep -Fx catalog
k exec probe -- curl -sS --max-time 6 -o /dev/null -w '%{http_code}' -H 'Host: wrong.test' http://edge:8080/items | grep -Fx 404

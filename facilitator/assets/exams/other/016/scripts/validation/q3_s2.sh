#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n proxy "$@"; }
k exec probe -- curl -sS --max-time 6 -fi -H 'Host: catalog.test' http://edge:8080/items | tr -d '\r' | grep -iFx 'x-edge: catalog-proxy'

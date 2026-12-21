#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
k exec probe -- curl -fsS --max-time 5 -H 'Host: shop.test'  http://traefik.kube-system.svc/orders | grep -Fx stable
k exec probe -- curl -sS --max-time 5 -H 'Host: shop.test' -H 'X-Preview: beta' -w ' %{http_code}' http://traefik.kube-system.svc/admin | tail -1 | grep -E ' 404$'
k exec probe -- curl -sS --max-time 5 -H 'Host: other.test'  -w ' %{http_code}' http://traefik.kube-system.svc/orders | tail -1 | grep -E ' 404$'

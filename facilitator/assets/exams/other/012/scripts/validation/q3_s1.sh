#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
k exec probe -- curl -fsS --max-time 5 -H 'Host: shop.test' -H 'X-Preview: beta' http://traefik.kube-system.svc/orders | grep -Fx preview
k exec probe -- curl -fsS --max-time 5 -H 'Host: shop.test' -H 'X-Preview: off' http://traefik.kube-system.svc/orders | grep -Fx stable

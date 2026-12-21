#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
k get httproute shop -o json | jq -e 'any(.status.parents[]; .parentRef.name=="edge" and any(.conditions[]; .type=="ResolvedRefs" and .status=="True"))'
k exec probe -- curl -fsS --max-time 5 -H 'Host: shop.test'  http://traefik.kube-system.svc/orders | grep -Fx stable

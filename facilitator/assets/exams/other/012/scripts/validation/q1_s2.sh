#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
k get httproute shop -o json | jq -e 'any(.status.parents[]; .parentRef.name=="edge" and .parentRef.namespace=="platform" and .controllerName=="traefik.io/gateway-controller" and any(.conditions[]; .type=="Accepted" and .status=="True"))'

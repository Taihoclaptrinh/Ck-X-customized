#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
kubectl -n platform get gateway edge -o json | jq -e '.spec.gatewayClassName=="traefik" and (.spec.listeners|length==1) and any(.spec.listeners[]; .name=="web" and .protocol=="HTTP" and .port==8000 and .allowedRoutes.namespaces.from=="Selector" and .allowedRoutes.namespaces.selector.matchLabels["edge-access"]=="granted")'

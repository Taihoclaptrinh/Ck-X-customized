#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n services "$@"; }
k get networkpolicy protect -o json | jq -e '.spec.podSelector.matchLabels.app=="api" and any(.spec.ingress[].from[];.namespaceSelector.matchLabels["kubernetes.io/metadata.name"]=="clients" and .podSelector.matchLabels.role=="frontend")'
kubectl -n clients exec front -- curl -fsS --connect-timeout 2 --max-time 4 http://api.services.svc.cluster.local:5678 | grep -Fx api

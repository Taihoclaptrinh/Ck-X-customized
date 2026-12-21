#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n services "$@"; }
kubectl -n clients get networkpolicy outbound -o json | jq -e '.spec.podSelector.matchLabels.role=="frontend" and any(.spec.egress[]; any(.to[]; .podSelector.matchLabels["k8s-app"]=="kube-dns" and .namespaceSelector.matchLabels["kubernetes.io/metadata.name"]=="kube-system") and ([.ports[]|select(.port==53)|.protocol]|unique)==["TCP","UDP"])'
kubectl -n clients exec front -- curl -fsS --connect-timeout 2 --max-time 4 http://api.services.svc.cluster.local:5678 | grep -Fx api

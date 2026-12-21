#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n argocd "$@"; }
k get application cart -o json | jq -e '.status.sync.status=="Synced"'
kubectl -n shop get deploy kustomize-guestbook-ui -o json | jq -e '.spec.replicas==1 and .status.readyReplicas==1'

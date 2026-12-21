#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n argocd "$@"; }
k get application cart -o json | jq -e '.status | .sync.status=="Synced" and .health.status=="Healthy"'
kubectl -n shop get svc kustomize-guestbook-ui

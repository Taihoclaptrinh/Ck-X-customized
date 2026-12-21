#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n argocd "$@"; }
k get application cart -o json | jq -e '.spec | .project=="storefront" and .source.path=="kustomize-guestbook" and .source.targetRevision=="8088f4c0d970abb09e250248cc97e35623447cb5" and .source.repoURL=="https://github.com/argoproj/argocd-example-apps.git" and .destination.namespace=="shop"'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sandbox "$@"; }
kubectl get ns secure -o json | jq -e '.metadata.labels | .["pod-security.kubernetes.io/enforce"]=="restricted" and .["pod-security.kubernetes.io/enforce-version"]=="v1.33"'
if msg=$(kubectl -n secure run unsafe --image=busybox:1.36 --dry-run=server 2>&1); then exit 1; fi
grep -F 'violates PodSecurity' <<< "$msg"

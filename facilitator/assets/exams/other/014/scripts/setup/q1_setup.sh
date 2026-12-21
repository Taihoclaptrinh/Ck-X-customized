#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns sandbox --dry-run=client -o yaml | kubectl apply -f -
for ns in budget secure; do
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
done
kubectl -n budget run baseline --image=busybox:1.36 --overrides='{"spec":{"containers":[{"name":"baseline","image":"busybox:1.36","command":["sleep","86400"],"resources":{"requests":{"cpu":"400m","memory":"128Mi"}}}]}}'

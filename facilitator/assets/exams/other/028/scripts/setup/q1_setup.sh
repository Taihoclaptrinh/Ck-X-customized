#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns queue --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install keda keda --repo https://kedacore.github.io/charts --version 2.18.3 --namespace keda --create-namespace --wait --timeout=5m
kubectl -n queue run redis --image=redis:7-alpine --port=6379
kubectl -n queue expose pod redis --port=6379
kubectl -n queue wait --for=condition=Ready pod/redis --timeout=150s
kubectl -n queue create deployment consumer --image=registry.k8s.io/pause:3.10 --replicas=0

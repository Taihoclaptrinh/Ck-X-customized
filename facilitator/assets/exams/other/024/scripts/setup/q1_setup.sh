#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns release --dry-run=client -o yaml | kubectl apply -f -
kubectl -n release create deploy site --image=nginx:1.27-alpine --replicas=3
kubectl -n release rollout status deploy/site --timeout=180s
kubectl -n release expose deploy site --port=80
kubectl -n release run client --image=busybox:1.36 --restart=Never --command -- sleep 86400
kubectl -n release wait --for=condition=Ready pod/client --timeout=120s

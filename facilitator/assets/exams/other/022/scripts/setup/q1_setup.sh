#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns owners --dry-run=client -o yaml | kubectl apply -f -
kubectl -n owners create deploy old --image=nginx:1.27-alpine --replicas=1
kubectl -n owners rollout status deploy/old --timeout=180s
kubectl -n owners create deploy keep --image=nginx:1.27-alpine --replicas=1
kubectl -n owners rollout status deploy/keep --timeout=180s
kubectl -n owners apply -f - <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: invoice, finalizers: [training.ckx.io/archive]}
data: {order: "712", status: paid}
YAML
kubectl -n owners delete cm invoice --wait=false
kubectl -n owners get rs -l app=old -o jsonpath='{.items[0].metadata.name}' >/tmp/exam/old
kubectl -n owners get rs -l app=keep -o jsonpath='{.items[0].metadata.name}' >/tmp/exam/keep

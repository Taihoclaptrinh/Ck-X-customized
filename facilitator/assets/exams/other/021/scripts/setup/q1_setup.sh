#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns control --dry-run=client -o yaml | kubectl apply -f -
kubectl -n control create deploy cart --image=nginx:1.27-alpine --replicas=2
kubectl -n control rollout status deploy/cart --timeout=180s
kubectl -n control get pods -l app=cart -o jsonpath='{.items[0].metadata.uid}' >/tmp/exam/old-uid
kubectl -n control create serviceaccount observer
cat >/tmp/exam/cache.txt <<'DATA'
LIST rv=rv-a keys=cart,legacy
WATCH from rv-a MODIFIED cart rv-b
disconnect
WATCH from rv-b HTTP 410 Gone
fresh LIST rv=rv-d keys=cart,pay
WATCH from rv-d DELETED pay rv-e
DATA

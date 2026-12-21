#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns services --dry-run=client -o yaml | kubectl apply -f -
kubectl create ns clients
kubectl -n services create deployment api --image=hashicorp/http-echo:1.0 -- /http-echo -text=api
kubectl -n services expose deployment api --port=5678
kubectl -n services create deployment other --image=hashicorp/http-echo:1.0 -- /http-echo -text=other
kubectl -n services expose deployment other --port=5678
kubectl -n services patch svc api -p '{"spec":{"selector":{"app":"missing"}}}'
kubectl -n clients run front --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
kubectl -n clients run guest --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
kubectl -n services run impostor --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
kubectl -n clients label pod front role=frontend
kubectl -n clients label pod guest role=guest
kubectl -n services label pod impostor role=frontend
kubectl -n services rollout status deployment/api --timeout=120s
kubectl -n services rollout status deployment/other --timeout=120s

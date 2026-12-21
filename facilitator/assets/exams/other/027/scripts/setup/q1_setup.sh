#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns sizing --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install sizing https://charts.fairwinds.com/stable/vpa-5.2.2.tgz -n sizing --set updater.enabled=false --set admissionController.enabled=false --set metrics-server.enabled=false --wait --timeout=5m
kubectl -n sizing create deploy web --image=nginx:1.27-alpine --replicas=1
kubectl -n sizing rollout status deploy/web --timeout=180s
kubectl -n sizing set resources deploy/web --requests=cpu=250m,memory=256Mi --limits=cpu=500m,memory=320Mi

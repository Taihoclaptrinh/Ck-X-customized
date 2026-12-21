#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -
cp -R /tmp/exam-assets/scripts/starter/. .
cp -R /tmp/exam-assets/scripts/shared/web .
helm upgrade --install checkout web -n shop --set stage=prod --atomic --wait --timeout 180s

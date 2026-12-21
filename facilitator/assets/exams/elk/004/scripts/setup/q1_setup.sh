#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace logs --dry-run=client -o yaml | kubectl apply -f -
cp -R /tmp/exam-assets/scripts/starter/. .
chmod +x run.sh

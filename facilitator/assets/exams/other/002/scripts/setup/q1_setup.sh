#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam/{q1,q3,checkout}
cp -Rn /tmp/exam-assets/scripts/starter/. /tmp/exam/checkout/
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -

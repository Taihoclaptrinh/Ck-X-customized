#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns mesh --dry-run=client -o yaml | kubectl apply -f -
cd /tmp/exam
curl -fsSL https://istio.io/downloadIstio | ISTIO_VERSION=1.32.0 sh -
./istio-1.32.0/bin/istioctl install --set profile=minimal -y
kubectl -n mesh create deployment billing --image=hashicorp/http-echo:1.0 -- /http-echo -text=billing
kubectl -n mesh expose deployment billing --port=5678
kubectl -n mesh patch service billing --type=json -p '[{"op":"add","path":"/spec/ports/0/name","value":"http"}]'
for name in checkout audit; do
  kubectl -n mesh create sa "$name"
  kubectl -n mesh create deployment "$name" --image=curlimages/curl:8.12.1 --dry-run=client -o json -- sleep 86400 | jq --arg n "$name" '.spec.template.spec.containers[0].name=$n' | kubectl apply -f -
  kubectl -n mesh set serviceaccount deployment/"$name" "$name"
done
kubectl -n mesh run plain --labels=sidecar.istio.io/inject=false --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
kubectl -n mesh wait --for=condition=Ready pod/plain --timeout=120s

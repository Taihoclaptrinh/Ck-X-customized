#!/bin/bash
set -euo pipefail
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.6.1/experimental-install.yaml
ISTIO_VERSION=1.32.0
cd /tmp
if [ ! -x "/tmp/istio-${ISTIO_VERSION}/bin/istioctl" ]; then
  curl -fsSL https://istio.io/downloadIstio | ISTIO_VERSION="$ISTIO_VERSION" sh -
fi
"/tmp/istio-${ISTIO_VERSION}/bin/istioctl" install --set profile=default -y
kubectl create namespace jwt-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace telemetry-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace gateway-api-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace backend-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace jwt-lab istio-injection=enabled --overwrite
kubectl label namespace telemetry-lab istio-injection=enabled --overwrite
kubectl label namespace gateway-api-lab istio-injection=enabled --overwrite
kubectl -n backend-lab create deployment shop --image=hashicorp/http-echo:1.0 -- /http-echo -text=shop
kubectl -n backend-lab expose deployment shop --port=5678
kubectl -n backend-lab rollout status deployment/shop --timeout=180s

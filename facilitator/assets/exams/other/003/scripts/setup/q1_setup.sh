#!/bin/bash
set -euo pipefail

ISTIO_VERSION=1.32.0
cd /tmp
if [ ! -x "/tmp/istio-${ISTIO_VERSION}/bin/istioctl" ]; then
  curl -fsSL https://istio.io/downloadIstio | ISTIO_VERSION="$ISTIO_VERSION" sh -
fi
"/tmp/istio-${ISTIO_VERSION}/bin/istioctl" install --set profile=default -y

kubectl create namespace sidecar-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl -n sidecar-lab create deployment catalog --image=hashicorp/http-echo:1.0 -- /http-echo -text=catalog
kubectl -n sidecar-lab expose deployment catalog --port=5678
kubectl -n sidecar-lab rollout status deployment/catalog --timeout=180s

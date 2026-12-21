#!/bin/bash
set -euo pipefail
for version in 1.31.0 1.32.0; do
  if [ ! -x "/tmp/istio-${version}/bin/istioctl" ]; then
    cd /tmp
    curl -fsSL https://istio.io/downloadIstio | ISTIO_VERSION="$version" sh -
  fi
done
helm install istio-base /tmp/istio-1.31.0/manifests/charts/base -n istio-system --create-namespace --wait
helm install istiod-1-31 /tmp/istio-1.31.0/manifests/charts/istio-control/istio-discovery -n istio-system --set revision=1-31 --wait
kubectl create namespace upgrade-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace upgrade-lab istio.io/rev=1-31 --overwrite
kubectl -n upgrade-lab create deployment catalog --image=hashicorp/http-echo:1.0 -- /http-echo -text=catalog
kubectl -n upgrade-lab rollout status deployment/catalog --timeout=180s

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns shop --dry-run=client -o yaml | kubectl apply -f -
for ns in platform backend; do
  kubectl create ns "$ns" --dry-run=client -o yaml | kubectl apply -f -
done
kubectl label ns shop edge-access=granted --overwrite
kubectl wait --for=create crd/gatewayclasses.gateway.networking.k8s.io --timeout=180s
kubectl -n kube-system apply -f - <<'YAML'
apiVersion: helm.cattle.io/v1
kind: HelmChartConfig
metadata: {name: traefik}
spec:
  valuesContent: |
    providers:
      kubernetesGateway:
        enabled: true
    gateway:
      enabled: false
    gatewayClass:
      enabled: false
---
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata: {name: traefik}
spec:
  controllerName: traefik.io/gateway-controller
YAML
kubectl -n shop run probe --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
for item in backend/stable shop/preview; do
  ns=${item%/*}
  name=${item#*/}
  kubectl -n "$ns" create deployment "$name" --image=hashicorp/http-echo:1.0 -- /http-echo -text="$name"
  kubectl -n "$ns" expose deployment "$name" --port=5678
done
kubectl -n shop apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: shop}
spec:
  parentRefs: [{name: edge, namespace: platform, sectionName: web}]
  hostnames: [shop.test]
  rules:
  - matches:
    - path: {type: PathPrefix, value: /orders}
    backendRefs: [{name: stable, namespace: backend, port: 5678}]
YAML
kubectl wait --for=condition=Accepted gatewayclass/traefik --timeout=240s
kubectl -n shop wait --for=condition=Ready pod/probe --timeout=120s
kubectl -n backend rollout status deployment/stable --timeout=120s
kubectl -n shop rollout status deployment/preview --timeout=120s

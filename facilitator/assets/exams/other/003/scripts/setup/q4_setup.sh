#!/bin/bash
set -euo pipefail
kubectl create namespace gateway-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace gateway-lab istio-injection=enabled --overwrite
kubectl -n gateway-lab create deployment shop --image=nginx:1.25
kubectl -n gateway-lab expose deployment shop --port=80 --target-port=80
kubectl -n gateway-lab rollout status deployment/shop --timeout=180s
kubectl -n gateway-lab apply -f - <<'EOF'
apiVersion: networking.istio.io/v1
kind: Gateway
metadata:
  name: edge
spec:
  selector:
    istio: ingressgateway
  servers:
  - port:
      number: 80
      name: http
      protocol: HTTP
    hosts:
    - shop.example.test
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: shop
spec:
  hosts:
  - shop.example.test
  gateways:
  - edge
  http:
  - route:
    - destination:
        host: shpo
        port:
          number: 80
EOF

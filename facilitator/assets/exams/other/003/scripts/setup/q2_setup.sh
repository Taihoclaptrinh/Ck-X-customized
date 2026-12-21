#!/bin/bash
set -euo pipefail
kubectl create namespace routing-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace routing-lab istio-injection=enabled --overwrite
for version in v1 v2; do
  kubectl -n routing-lab create deployment "reviews-${version}" --image=hashicorp/http-echo:1.0 -- /http-echo "-text=${version}"
  kubectl -n routing-lab patch deployment "reviews-${version}" --type=merge -p "{\"spec\":{\"template\":{\"metadata\":{\"labels\":{\"istio-app\":\"reviews\",\"version\":\"${version}\"}}}}}"
done
kubectl -n routing-lab apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: reviews
spec:
  selector:
    istio-app: reviews
  ports:
  - name: http
    port: 5678
    targetPort: 5678
EOF
kubectl -n routing-lab rollout status deployment/reviews-v1 --timeout=180s
kubectl -n routing-lab rollout status deployment/reviews-v2 --timeout=180s

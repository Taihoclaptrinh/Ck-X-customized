#!/bin/bash
set -euo pipefail
ISTIO_VERSION=1.32.0
cd /tmp
if [ ! -x "/tmp/istio-${ISTIO_VERSION}/bin/istioctl" ]; then
  curl -fsSL https://istio.io/downloadIstio | ISTIO_VERSION="$ISTIO_VERSION" sh -
fi
"/tmp/istio-${ISTIO_VERSION}/bin/istioctl" install --set profile=default --set 'components.egressGateways[0].name=istio-egressgateway' --set 'components.egressGateways[0].enabled=true' -y
kubectl create namespace traffic-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace traffic-lab istio-injection=enabled --overwrite
for version in v1 v2; do
  kubectl -n traffic-lab create deployment "reviews-${version}" --image=hashicorp/http-echo:1.0 -- /http-echo "-text=${version}"
  kubectl -n traffic-lab patch deployment "reviews-${version}" --type=merge -p "{\"spec\":{\"template\":{\"metadata\":{\"labels\":{\"istio-app\":\"reviews\",\"version\":\"${version}\"}}}}}"
done
kubectl -n traffic-lab apply -f - <<'EOF'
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
kubectl -n traffic-lab apply -f - <<'EOF'
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: reviews
spec:
  host: reviews
  subsets:
  - name: v1
    labels:
      version: v1
  - name: v2
    labels:
      version: v2
EOF
kubectl -n traffic-lab rollout status deployment/reviews-v1 --timeout=180s
kubectl -n traffic-lab rollout status deployment/reviews-v2 --timeout=180s
kubectl create namespace egress-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace egress-lab istio-injection=enabled --overwrite

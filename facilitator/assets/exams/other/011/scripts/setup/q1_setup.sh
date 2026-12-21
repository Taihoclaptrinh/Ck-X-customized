#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns pki --dry-run=client -o yaml | kubectl apply -f -
kubectl apply --server-side -f https://github.com/cert-manager/cert-manager/releases/download/v1.17.2/cert-manager.yaml
kubectl wait --for=condition=Established crd/certificates.cert-manager.io
kubectl -n cert-manager rollout status deployment/cert-manager-webhook --timeout=240s
kubectl -n cert-manager rollout status deployment/cert-manager --timeout=240s
kubectl -n cert-manager rollout status deployment/cert-manager-cainjector --timeout=240s
for attempt in {1..30}; do
  if kubectl -n pki apply -f - <<'YAML'
apiVersion: cert-manager.io/v1
kind: Certificate
metadata: {name: api}
spec:
  secretName: api-tls
  issuerRef: {name: missing, kind: Issuer}
  dnsNames: [api.pki.svc]
  privateKey: {rotationPolicy: Always}
  duration: 72h
  renewBefore: 24h
YAML
  then exit 0; fi
  sleep 2
done
exit 1

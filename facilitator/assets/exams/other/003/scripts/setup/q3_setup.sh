#!/bin/bash
set -euo pipefail
kubectl create namespace security-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace security-lab istio-injection=enabled --overwrite
kubectl -n security-lab create serviceaccount client
kubectl -n security-lab create serviceaccount stranger
kubectl -n security-lab create deployment api --image=hashicorp/http-echo:1.0 -- /http-echo -text=api
kubectl -n security-lab expose deployment api --port=5678
for account in client stranger; do
  kubectl -n security-lab apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${account}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ${account}
  template:
    metadata:
      labels:
        app: ${account}
    spec:
      serviceAccountName: ${account}
      containers:
      - name: curl
        image: curlimages/curl:8.16.0
        command: ["sh", "-c", "sleep 3600"]
EOF
done
kubectl -n security-lab rollout status deployment/api --timeout=180s
kubectl -n security-lab rollout status deployment/client --timeout=180s
kubectl -n security-lab rollout status deployment/stranger --timeout=180s

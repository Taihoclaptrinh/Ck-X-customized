#!/bin/bash
set -e
kubectl delete namespace probe-debug --ignore-not-found=true --wait=true
kubectl create namespace probe-debug
kubectl apply -n probe-debug -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: health-check
spec:
  replicas: 1
  selector:
    matchLabels:
      app: health-check
  template:
    metadata:
      labels:
        app: health-check
    spec:
      containers:
      - name: nginx
        image: nginx:1.19
        livenessProbe:
          httpGet:
            path: /healthz
            port: 80
          initialDelaySeconds: 5
          periodSeconds: 3
          failureThreshold: 2
EOF

#!/bin/bash
set -e
kubectl delete namespace service-debug --ignore-not-found=true --wait=true
kubectl create namespace service-debug
kubectl apply -n service-debug -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: store
spec:
  replicas: 1
  selector:
    matchLabels:
      app: store
  template:
    metadata:
      labels:
        app: store
    spec:
      containers:
      - name: nginx
        image: nginx:1.19
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: store-svc
spec:
  selector:
    app: frontend
  ports:
  - port: 80
    targetPort: 80
EOF
kubectl rollout status deployment/store -n service-debug --timeout=120s

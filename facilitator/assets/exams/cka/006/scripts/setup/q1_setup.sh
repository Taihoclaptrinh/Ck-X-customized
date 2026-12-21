#!/bin/bash
set -e
kubectl delete namespace maintenance-lab --ignore-not-found=true --wait=true
kubectl create namespace maintenance-lab
NODE=$(kubectl get nodes -o name | grep -m1 'agent' | cut -d/ -f2)
kubectl label node "$NODE" maintenance-target=true --overwrite
kubectl apply -n maintenance-lab -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: maintenance-canary
spec:
  nodeSelector:
    maintenance-target: "true"
  containers:
  - name: canary
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 4
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: nginx
        image: nginx:1.19
EOF
kubectl rollout status deployment/web -n maintenance-lab --timeout=120s
kubectl wait --for=condition=Ready pod/maintenance-canary -n maintenance-lab --timeout=120s

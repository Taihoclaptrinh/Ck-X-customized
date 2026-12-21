#!/bin/bash
set -e
kubectl delete namespace dns-debug --ignore-not-found=true --wait=true
kubectl create namespace dns-debug
kubectl create deployment api -n dns-debug --image=nginx:1.19 --replicas=1
kubectl patch deployment api -n dns-debug --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"app":"api"}}}}}'
kubectl expose deployment api -n dns-debug --name=api-svc --port=80 --target-port=80
kubectl apply -n dns-debug -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: dns-client
spec:
  replicas: 1
  selector:
    matchLabels:
      app: dns-client
  template:
    metadata:
      labels:
        app: dns-client
    spec:
      dnsPolicy: None
      dnsConfig:
        nameservers:
        - 192.0.2.53
      containers:
      - name: client
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]
EOF
kubectl rollout status deployment/api -n dns-debug --timeout=120s
kubectl rollout status deployment/dns-client -n dns-debug --timeout=120s

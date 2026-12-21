#!/bin/bash
set -e
kubectl delete namespace scheduling-debug --ignore-not-found=true --wait=true
kubectl create namespace scheduling-debug
kubectl apply -n scheduling-debug -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: queue-worker
spec:
  nodeSelector:
    practice-node: ready
  containers:
  - name: worker
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
EOF

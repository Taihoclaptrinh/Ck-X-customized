#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns discovery --dry-run=client -o yaml | kubectl apply -f -
kubectl -n discovery run probe --image=busybox:1.36 --restart=Never --command -- sleep 86400
kubectl -n discovery wait --for=condition=Ready pod/probe --timeout=120s
kubectl -n discovery apply -f - <<'YAML'
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: shard}
spec:
  serviceName: peers
  replicas: 2
  selector: {matchLabels: {app: shard}}
  template:
    metadata: {labels: {app: shard}}
    spec:
      containers: [{name: web, image: nginx:1.27-alpine}]
YAML
kubectl -n discovery rollout status sts/shard --timeout=180s
kubectl -n discovery get pod shard-0 -o jsonpath='{.metadata.uid}' >/tmp/exam/uid
cat >/tmp/exam/dns.yaml <<'DATA'
apiVersion: v1
kind: Pod
metadata: {name: broken}
spec:
  dnsPolicy: None
  dnsConfig: {nameservers: ["192.0.2.1"]}
  containers: [{name: client, image: busybox:1.36, command: [sleep, "86400"]}]
DATA
kubectl -n discovery apply -f /tmp/exam/dns.yaml

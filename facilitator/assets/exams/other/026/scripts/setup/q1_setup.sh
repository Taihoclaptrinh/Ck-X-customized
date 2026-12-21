#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns priority --dry-run=client -o yaml | kubectl apply -f -
kubectl wait --for=condition=Ready nodes --all --timeout=180s
node=$(kubectl get nodes -o json | jq -r '[.items[]|select(.spec.unschedulable!=true and all(.spec.taints[]?;.effect!="NoSchedule"))][0].metadata.name')
kubectl label node "$node" training.ckx.io/slot=single --overwrite
kubectl -n priority apply -f - <<'YAML'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: offline}
value: -100
globalDefault: false
preemptionPolicy: Never
YAML
kubectl -n priority apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: low}
spec:
  nodeSelector: {training.ckx.io/slot: single}
  priorityClassName: offline
  terminationGracePeriodSeconds: 1
  containers:
  - name: hold
    image: registry.k8s.io/pause:3.10
    ports: [{containerPort: 3100, hostPort: 18081}]
YAML
kubectl -n priority wait --for=condition=Ready pod/low --timeout=120s
cat >/tmp/exam/waiting.yaml <<'DATA'
apiVersion: v1
kind: Pod
metadata: {name: waiting}
spec:
  nodeSelector: {training.ckx.io/slot: single}
  priorityClassName: queued
  terminationGracePeriodSeconds: 1
  containers:
  - name: hold
    image: registry.k8s.io/pause:3.10
    ports: [{containerPort: 3100, hostPort: 18081}]
DATA
cat >/tmp/exam/urgent.yaml <<'DATA'
apiVersion: v1
kind: Pod
metadata: {name: urgent}
spec:
  nodeSelector: {training.ckx.io/slot: single}
  priorityClassName: urgent
  terminationGracePeriodSeconds: 1
  containers:
  - name: hold
    image: registry.k8s.io/pause:3.10
    ports: [{containerPort: 3100, hostPort: 18081}]
DATA

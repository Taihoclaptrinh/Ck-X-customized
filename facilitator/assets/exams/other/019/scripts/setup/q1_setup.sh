#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns placement --dry-run=client -o yaml | kubectl apply -f -
for attempt in {1..60}; do
  if [[ $(kubectl get nodes -o name | wc -l) -eq 3 ]]; then break; fi
  sleep 2
done
kubectl wait --for=condition=Ready nodes --all --timeout=180s
mapfile -t nodes < <(kubectl get nodes -o name | sort)
[[ ${#nodes[@]} == 3 ]]
kubectl label "${nodes[0]}" "${nodes[1]}" lab-zone=a --overwrite
kubectl label "${nodes[2]}" lab-zone=b --overwrite
for app in cache web batch; do
  kubectl -n placement create deploy "$app" --image=registry.k8s.io/pause:3.10 --replicas=3 --dry-run=client -o json | jq '.spec.strategy={"type":"Recreate"}' | kubectl apply -f -
done
kubectl -n placement scale deployment/web --replicas=5
kubectl -n placement scale deployment/batch --replicas=4
kubectl -n placement patch deploy batch --type=merge -p '{"spec": {"template": {"spec": {"affinity": {"podAntiAffinity": {"requiredDuringSchedulingIgnoredDuringExecution": [{"labelSelector": {"matchLabels": {"app": "batch"}}, "topologyKey": "kubernetes.io/hostname"}]}}}}}}'

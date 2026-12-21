#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns pressure --dry-run=client -o yaml | kubectl apply -f -
kubectl -n pressure create deploy worker --image=registry.k8s.io/pause:3.10 --replicas=1
kubectl -n pressure rollout status deploy/worker --timeout=180s
cat >/tmp/exam/node-event.txt <<'DATA'
nodefs.available=6% threshold=10%
MemoryPressure=False DiskPressure=True
Pod status.phase=Failed reason=Evicted
message=The node was low on resource: ephemeral-storage
container logs=1.4Gi emptyDir=8Gi
DATA

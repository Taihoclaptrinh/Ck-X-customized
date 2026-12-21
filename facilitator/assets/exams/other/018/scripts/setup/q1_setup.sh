#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns scale --dry-run=client -o yaml | kubectl apply -f -
cat > /tmp/exam/load.sh <<'LOAD'
kubectl -n scale run load --image=busybox:1.36 --restart=Never --overrides='{"spec":{"activeDeadlineSeconds":150,"containers":[{"name":"load","image":"busybox:1.36","command":["sh","-c","while true; do wget -qO- http://api >/dev/null; done"],"resources":{"limits":{"cpu":"100m","memory":"32Mi"}}}]}}'
LOAD
kubectl -n scale create deployment api --image=registry.k8s.io/hpa-example --dry-run=client -o json | jq '.spec.strategy={"type":"Recreate"} | .spec.template.spec.containers[0].resources={"requests":{"memory":"32Mi"},"limits":{"memory":"128Mi"}}' | kubectl apply -f -
kubectl -n scale expose deploy api --port=80
kubectl -n scale apply -f - <<'YAML'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: api}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: api}
  minReplicas: 1
  maxReplicas: 2
  metrics:
  - type: Resource
    resource:
      name: cpu
      target: {type: Utilization, averageUtilization: 80}
YAML
kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=180s

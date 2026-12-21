#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace logs --dry-run=client -o yaml | kubectl apply -f -
cp -R /tmp/exam-assets/scripts/starter/. .
/tmp/exam-assets/scripts/shared/elastic.sh
/tmp/exam-assets/scripts/shared/kibana.sh
kubectl -n logs create cm ship --from-file=fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: ship}
spec:
  replicas: 1
  selector: {matchLabels: {app: ship}}
  template:
    metadata: {labels: {app: ship}}
    spec:
      containers:
      - name: fluentd
        image: fluent/fluentd:v1.16-debian-1
        command: ["fluentd","-c","/config/fluent.conf"]
        volumeMounts: [{name: conf, mountPath: /config}]
      volumes: [{name: conf, configMap: {name: ship}}]
YAML

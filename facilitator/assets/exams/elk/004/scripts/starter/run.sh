#!/bin/bash
set -euo pipefail
cd /tmp/exam
kubectl -n logs create cm pipeline --from-file=main.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs delete job parse --ignore-not-found
kubectl -n logs apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata: {name: parse}
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: logstash
        image: docker.elastic.co/logstash/logstash:8.17.3
        env:
        - {name: LS_JAVA_OPTS, value: "-Xms384m -Xmx384m"}
        - {name: XPACK_MONITORING_ENABLED, value: "false"}
        - {name: PIPELINE_WORKERS, value: "1"}
        resources: {limits: {memory: 1Gi}}
        volumeMounts: [{name: pipeline, mountPath: /usr/share/logstash/pipeline}]
      volumes: [{name: pipeline, configMap: {name: pipeline}}]
YAML
kubectl -n logs wait --for=condition=complete job/parse --timeout=300s || { kubectl -n logs logs job/parse; exit 1; }
kubectl -n logs logs job/parse

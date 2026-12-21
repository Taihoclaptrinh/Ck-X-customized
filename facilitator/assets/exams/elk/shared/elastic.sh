#!/bin/bash
set -euo pipefail
cp /tmp/exam-assets/scripts/shared/api /tmp/exam/api
chmod +x /tmp/exam/api
kubectl -n logs apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: es, labels: {app: es}}
spec:
  containers:
  - name: es
    image: docker.elastic.co/elasticsearch/elasticsearch:8.17.3
    env:
    - {name: discovery.type, value: single-node}
    - {name: xpack.security.enabled, value: "false"}
    - {name: node.store.allow_mmap, value: "false"}
    - {name: ingest.geoip.downloader.enabled, value: "false"}
    - {name: ES_JAVA_OPTS, value: "-Xms512m -Xmx512m"}
    resources: {requests: {memory: 768Mi}, limits: {memory: 1280Mi}}
    readinessProbe:
      httpGet: {path: /_cluster/health, port: 9200}
      periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata: {name: es}
spec:
  selector: {app: es}
  ports: [{port: 9200}]
YAML
kubectl -n logs wait --for=condition=Ready pod/es --timeout=300s
/tmp/exam/api GET '/_cluster/health?wait_for_status=yellow&timeout=12s' | jq -e '.timed_out == false'

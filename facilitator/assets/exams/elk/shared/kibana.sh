#!/bin/bash
set -euo pipefail
kubectl -n logs apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: kibana, labels: {app: kibana}}
spec:
  containers:
  - name: kibana
    image: docker.elastic.co/kibana/kibana:8.17.3
    env:
    - {name: ELASTICSEARCH_HOSTS, value: '["http://es:9200"]'}
    - {name: XPACK_SECURITY_ENABLED, value: "false"}
    - {name: TELEMETRY_ENABLED, value: "false"}
    - {name: NODE_OPTIONS, value: "--max-old-space-size=768"}
    resources: {requests: {memory: 768Mi}, limits: {memory: 1536Mi}}
    readinessProbe:
      httpGet: {path: /api/status, port: 5601}
      periodSeconds: 10
      timeoutSeconds: 5
---
apiVersion: v1
kind: Service
metadata: {name: kibana}
spec:
  selector: {app: kibana}
  ports: [{port: 5601}]
YAML
kubectl -n logs wait --for=condition=Ready pod/kibana --timeout=360s

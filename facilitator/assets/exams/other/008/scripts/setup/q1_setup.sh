#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns metrics --dry-run=client -o yaml | kubectl apply -f -
cat > /tmp/exam/otel.yml <<'CONF'
receivers:
  prometheus:
    config:
      scrape_configs:
      - job_name: source
        scrape_interval: 5s
        static_configs:
        - targets: ['prom:9099']
processors:
  attributes:
    actions:
    - {key: team, value: checkout, action: upsert}
  batch:
    timeout: 2s
exporters:
  prometheus:
    endpoint: 0.0.0.0:8889
service:
  pipelines:
    metrics:
      receivers: [prometheus]
      processors: [batch]
      exporters: [prometheus]
CONF
kubectl -n metrics create configmap collector --from-file=otel.yml=/tmp/exam/otel.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n metrics apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: collector}
spec:
  selector: {matchLabels: {app: collector}}
  template:
    metadata: {labels: {app: collector}}
    spec:
      containers:
      - name: collector
        image: otel/opentelemetry-collector-contrib:0.123.0
        args: ["--config=/config/otel.yml"]
        volumeMounts:
        - {name: config, mountPath: /config}


      volumes:
      - name: config
        configMap: {name: collector}

---
apiVersion: v1
kind: Service
metadata: {name: collector}
spec:
  selector: {app: collector}
  ports:
  - {name: http, port: 8889, targetPort: 8889}
YAML
cat >/tmp/exam/rules.yml <<'EOF'
groups: []
EOF
cat > /tmp/exam/prom.yml <<'CONF'
global:
  scrape_interval: 5s
  evaluation_interval: 5s
scrape_configs:
- job_name: collector
  static_configs:
  - targets: ['collector:8889']
rule_files: [/config/rules.yml]
CONF
kubectl -n metrics create configmap prom --from-file=/tmp/exam/rules.yml --from-file=prom.yml=/tmp/exam/prom.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n metrics apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: prom}
spec:
  selector: {matchLabels: {app: prom}}
  template:
    metadata: {labels: {app: prom}}
    spec:
      containers:
      - name: prom
        image: prom/prometheus:v3.2.1
        args: ["--config.file=/config/prom.yml","--storage.tsdb.path=/prometheus"]
        volumeMounts:
        - {name: config, mountPath: /config}


      volumes:
      - name: config
        configMap: {name: prom}

---
apiVersion: v1
kind: Service
metadata: {name: prom}
spec:
  selector: {app: prom}
  ports:
  - {name: http, port: 9090, targetPort: 9090}
YAML

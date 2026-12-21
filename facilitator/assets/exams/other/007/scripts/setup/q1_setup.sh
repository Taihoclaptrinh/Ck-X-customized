#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns orders --dry-run=client -o yaml | kubectl apply -f -
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type tail
  path /logs/missing.log
  pos_file /tmp/orders.pos
  read_from_head true
  tag orders.app
  <parse>
    @type json
  </parse>
</source>
<match orders.**>
  @type stdout
</match>
CONF
kubectl -n orders create configmap read --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: read}
spec:
  selector: {matchLabels: {app: read}}
  template:
    metadata: {labels: {app: read}}
    spec:
      containers:
      - name: read
        image: fluent/fluentd:v1.16-debian-1
        command: ["fluentd","-c","/config/fluent.conf"]
        volumeMounts:
        - {name: config, mountPath: /config}
        - {name: logs, mountPath: /logs, readOnly: true}
      - name: writer
        image: busybox:1.36
        command: [sh, -c]
        args:
        - |
          while true; do
            for level in INFO ERROR; do
              echo "{\"level\":\"$level\",\"order\":\"cart-42\"}" >> /logs/events.log
            done
            sleep 3
          done
        volumeMounts:
        - {name: logs, mountPath: /logs}
      volumes:
      - name: config
        configMap: {name: read}
      - {name: logs, emptyDir: {sizeLimit: 32Mi}}
---
apiVersion: v1
kind: Service
metadata: {name: read}
spec:
  selector: {app: read}
  ports:
  - {port: 24224, targetPort: 24224}
YAML
cp /tmp/exam/fluent.conf /tmp/exam/read.conf
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type tail
  path /logs/events.log
  pos_file /tmp/orders.pos
  read_from_head true
  tag orders.app
  <parse>
    @type json
  </parse>
</source>
<match orders.**>
  @type stdout
</match>
CONF
kubectl -n orders create configmap filter --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: filter}
spec:
  selector: {matchLabels: {app: filter}}
  template:
    metadata: {labels: {app: filter}}
    spec:
      containers:
      - name: filter
        image: fluent/fluentd:v1.16-debian-1
        command: ["fluentd","-c","/config/fluent.conf"]
        volumeMounts:
        - {name: config, mountPath: /config}
        - {name: logs, mountPath: /logs, readOnly: true}
      - name: writer
        image: busybox:1.36
        command: [sh, -c]
        args:
        - |
          while true; do
            for level in INFO ERROR; do
              echo "{\"level\":\"$level\",\"order\":\"cart-42\"}" >> /logs/events.log
            done
            sleep 3
          done
        volumeMounts:
        - {name: logs, mountPath: /logs}
      volumes:
      - name: config
        configMap: {name: filter}
      - {name: logs, emptyDir: {sizeLimit: 32Mi}}
---
apiVersion: v1
kind: Service
metadata: {name: filter}
spec:
  selector: {app: filter}
  ports:
  - {port: 24224, targetPort: 24224}
YAML
cp /tmp/exam/fluent.conf /tmp/exam/filter.conf
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type tail
  path /logs/events.log
  pos_file /tmp/orders.pos
  read_from_head true
  tag orders.app
  <parse>
    @type json
  </parse>
</source>
<filter orders.**>
  @type grep
  <regexp>
    key level
    pattern /^ERROR$/
  </regexp>
</filter>
<match orders.**>
  @type forward
  <server>
    host missing
    port 24224
  </server>
  <buffer>
    @type file
    path /tmp/forward
    flush_interval 2s
    retry_type exponential_backoff
    total_limit_size 16m
  </buffer>
</match>
CONF
kubectl -n orders create configmap ship --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: ship}
spec:
  selector: {matchLabels: {app: ship}}
  template:
    metadata: {labels: {app: ship}}
    spec:
      containers:
      - name: ship
        image: fluent/fluentd:v1.16-debian-1
        command: ["fluentd","-c","/config/fluent.conf"]
        volumeMounts:
        - {name: config, mountPath: /config}
        - {name: logs, mountPath: /logs, readOnly: true}
      - name: writer
        image: busybox:1.36
        command: [sh, -c]
        args:
        - |
          while true; do
            for level in INFO ERROR; do
              echo "{\"level\":\"$level\",\"order\":\"cart-42\"}" >> /logs/events.log
            done
            sleep 3
          done
        volumeMounts:
        - {name: logs, mountPath: /logs}
      volumes:
      - name: config
        configMap: {name: ship}
      - {name: logs, emptyDir: {sizeLimit: 32Mi}}
---
apiVersion: v1
kind: Service
metadata: {name: ship}
spec:
  selector: {app: ship}
  ports:
  - {port: 24224, targetPort: 24224}
YAML
cp /tmp/exam/fluent.conf /tmp/exam/ship.conf
cat > /tmp/exam/fluent.conf <<'CONF'
<source>
  @type forward
  bind 0.0.0.0
  port 24224
</source>
<match orders.**>
  @type stdout
</match>
CONF
kubectl -n orders create configmap sink --from-file=fluent.conf=/tmp/exam/fluent.conf --dry-run=client -o yaml | kubectl apply -f -
kubectl -n orders apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: sink}
spec:
  selector: {matchLabels: {app: sink}}
  template:
    metadata: {labels: {app: sink}}
    spec:
      containers:
      - name: sink
        image: fluent/fluentd:v1.16-debian-1
        command: ["fluentd","-c","/config/fluent.conf"]
        volumeMounts:
        - {name: config, mountPath: /config}


      volumes:
      - name: config
        configMap: {name: sink}

---
apiVersion: v1
kind: Service
metadata: {name: sink}
spec:
  selector: {app: sink}
  ports:
  - {port: 24224, targetPort: 24224}
YAML

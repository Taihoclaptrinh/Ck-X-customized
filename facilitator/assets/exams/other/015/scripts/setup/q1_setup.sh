#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns companions --dry-run=client -o yaml | kubectl apply -f -
cat >/tmp/exam/page.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata: {name: page}
spec:
  volumes:
  - {name: web, emptyDir: {}}
  initContainers:
  - name: helper
    image: busybox:1.36
    command: [sh, -c, 'while true; do echo shop >/web/index.html; sleep 5; done']
    volumeMounts: [{name: web, mountPath: /web}]
  containers:
  - name: app
    image: nginx:1.27-alpine
    volumeMounts: [{name: web, mountPath: /usr/share/nginx/html, readOnly: true}]
EOF
kubectl -n companions apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: page}
spec:
  volumes:
  - {name: web, emptyDir: {}}
  initContainers:
  - name: helper
    image: busybox:1.36
    command: [sh, -c, 'while true; do echo shop >/web/index.html; sleep 5; done']
    volumeMounts: [{name: web, mountPath: /web}]
  containers:
  - name: app
    image: nginx:1.27-alpine
    volumeMounts: [{name: web, mountPath: /usr/share/nginx/html, readOnly: true}]
YAML
cat >/tmp/exam/client.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata: {name: client}
spec:
  initContainers:
  - name: helper
    image: busybox:1.36
    restartPolicy: Always
    command: [sh, -c, 'echo ready >/tmp/index.html && httpd -f -p 8080 -h /tmp']
    startupProbe:
      httpGet: {path: /, port: 9090}
      periodSeconds: 1
  containers:
  - name: app
    image: busybox:1.36
    command: [sh, -c, 'wget -qO- http://127.0.0.1:8080 && sleep 86400']
EOF
kubectl -n companions apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: client}
spec:
  initContainers:
  - name: helper
    image: busybox:1.36
    restartPolicy: Always
    command: [sh, -c, 'echo ready >/tmp/index.html && httpd -f -p 8080 -h /tmp']
    startupProbe:
      httpGet: {path: /, port: 9090}
      periodSeconds: 1
  containers:
  - name: app
    image: busybox:1.36
    command: [sh, -c, 'wget -qO- http://127.0.0.1:8080 && sleep 86400']
YAML
cat >/tmp/exam/report.yaml <<'EOF'
apiVersion: batch/v1
kind: Job
metadata: {name: report}
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: helper
        image: busybox:1.36
        command: [sh, -c, 'while true; do echo watching; sleep 3; done']
      - name: app
        image: busybox:1.36
        command: [echo, report-ok]
EOF
kubectl -n companions apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata: {name: report}
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: helper
        image: busybox:1.36
        command: [sh, -c, 'while true; do echo watching; sleep 3; done']
      - name: app
        image: busybox:1.36
        command: [echo, report-ok]
YAML

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns proxy --dry-run=client -o yaml | kubectl apply -f -
kubectl -n proxy create deployment catalog --image=hashicorp/http-echo:1.0 -- /http-echo -text=catalog
kubectl -n proxy expose deployment catalog --port=5678
kubectl -n proxy run probe --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
cat >/tmp/exam/envoy.yaml <<'EOF'
static_resources:
  listeners:
  - name: edge
    address:
      socket_address: {address: 0.0.0.0, port_value: 8080}
    filter_chains:
    - filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: edge
          route_config:
            name: shop
            virtual_hosts:
            - name: catalog
              domains: ["*"]
              routes:
              - match: {prefix: /}
                route: {cluster: catalog, timeout: 2s}
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
  - name: catalog
    type: STRICT_DNS
    connect_timeout: 1s
    load_assignment:
      cluster_name: catalog
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address: {address: catalog, port_value: 5679}
EOF
kubectl -n proxy create configmap edge --from-file=/tmp/exam/envoy.yaml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n proxy apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: edge}
spec:
  selector: {matchLabels: {app: edge}}
  template:
    metadata: {labels: {app: edge}}
    spec:
      containers:
      - name: envoy
        image: envoyproxy/envoy:v1.33.2
        args: ["-c","/etc/envoy/envoy.yaml","--concurrency","1"]
        volumeMounts: [{name: conf, mountPath: /etc/envoy}]
      volumes:
      - name: conf
        configMap: {name: edge}
YAML
kubectl -n proxy expose deploy edge --port=8080

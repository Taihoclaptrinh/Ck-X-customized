#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
k get cm beat -o json | jq -e '.data["filebeat.yml"]|contains("/var/log/containers/orders-*_logs_*.log")'
./api GET /node-orders/_search | jq -e 'any(.hits.hits[]._source; .log.file.path|test("/orders-.*_logs_"))'

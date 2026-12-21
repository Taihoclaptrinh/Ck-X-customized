#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET /orders | jq -e '.orders | (.settings.index | .number_of_shards=="1" and .number_of_replicas=="0") and (.mappings.properties | .service.type=="keyword" and .status.type=="integer" and .latency.type=="long")'

#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api POST /checkout/_search @summary.json | jq -e '(.aggregations.by_service.buckets|sort_by(.key)|map([.key,.doc_count,.worst.value]))==[["api",2,865],["cart",2,845],["pay",2,830]]'
jq -e '.first_error=="pay" and .status==503 and .edge_ms==865' incident.json

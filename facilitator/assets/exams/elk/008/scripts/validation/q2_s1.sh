#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
jq -e '.query.term["trace_id.keyword"]!=null and .sort!=null' trace.json
./api POST /checkout/_search @trace.json | jq -e '(.hits.hits|map(._id))==["4","3","1"]'

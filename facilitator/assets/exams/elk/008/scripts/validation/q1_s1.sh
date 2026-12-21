#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
jq -e '.query.bool.filter|length>=2' edge.json
./api POST /checkout/_search @edge.json | jq -e '.hits.total.value==1 and .hits.hits[0]._id=="1"'

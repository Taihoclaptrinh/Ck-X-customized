#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET /quarantine/_search | jq -e '.hits.total.value==1 and .hits.hits[0]._id=="b" and .hits.hits[0]._source=={"id":"b","status":"timeout"}'

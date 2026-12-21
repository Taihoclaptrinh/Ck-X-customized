#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET '/node-orders/_search?q=app.status:503' | jq -e 'any(.hits.hits[]._source; .app.service=="orders" and .app.status==503 and .message!=null)'

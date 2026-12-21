#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET /api/data_views/data_view/shop | jq -e '.data_view | .title=="shop-*" and .timeFieldName=="@timestamp"'

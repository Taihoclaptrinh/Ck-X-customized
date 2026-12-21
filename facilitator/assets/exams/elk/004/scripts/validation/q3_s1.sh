#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
k get cm pipeline -o json | jq -r '.data["main.conf"]' | diff -B - main.conf
k get job parse -o json | jq -e '.status.succeeded==1'
k logs job/parse | jq -Rn '[inputs | fromjson? | select(.message!=null)]' | jq -e 'length==4 and all(.[]; if .message=="bad-line" then .route=="quarantine" elif .status>=500 then .route=="errors" else .route=="access" end) and ([.[]|.route]|sort)==["access","errors","errors","quarantine"]'

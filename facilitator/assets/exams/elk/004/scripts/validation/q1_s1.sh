#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
k get cm pipeline -o json | jq -r '.data["main.conf"]' | diff -B - main.conf
k get job parse -o json | jq -e '.status.succeeded==1'
k logs job/parse | jq -Rn '[inputs | fromjson? | select(.message!=null)]' | jq -e 'any(.[];.method=="POST" and .path=="/pay" and .status==503 and .ms==840) and any(.[];.method=="GET" and .path=="/cart" and .status==200 and .ms==12)'

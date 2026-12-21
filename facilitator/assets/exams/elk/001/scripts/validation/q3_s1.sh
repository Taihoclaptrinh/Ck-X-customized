#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
jq -e '..|objects|.range?.status? // empty | .gte==500 and .lt==600' errors.json
jq -e '.sort != null' errors.json
./api POST /orders/_search @errors.json | jq -e '(.hits.hits|map(._id))==["3","2"]'

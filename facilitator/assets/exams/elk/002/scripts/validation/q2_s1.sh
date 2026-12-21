#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
k get cm ship -o json | jq -e '.data["fluent.conf"]|contains("http://es:9200/efk-live/_doc")'
./api GET /efk-live/_search | jq -e '.hits.hits|length>0 and all(.[]._source; .level=="ERROR" and .msg=="payment timeout" and .["@timestamp"]!=null)'
./api GET '/efk-live/_count?q=level:INFO' | jq -e '.count==0'

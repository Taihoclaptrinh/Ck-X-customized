#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace logs --dry-run=client -o yaml | kubectl apply -f -
/tmp/exam-assets/scripts/shared/elastic.sh
./api PUT '/checkout/_doc/1?refresh=true' '{"trace_id":"r7","service":"api","status":500,"seq":3,"ms":865}'
./api PUT '/checkout/_doc/2?refresh=true' '{"trace_id":"r9","service":"pay","status":200,"seq":1,"ms":25}'
./api PUT '/checkout/_doc/3?refresh=true' '{"trace_id":"r7","service":"cart","status":502,"seq":2,"ms":845}'
./api PUT '/checkout/_doc/4?refresh=true' '{"trace_id":"r7","service":"pay","status":503,"seq":1,"ms":830}'
./api PUT '/checkout/_doc/5?refresh=true' '{"trace_id":"r9","service":"api","status":200,"seq":2,"ms":45}'
./api PUT '/checkout/_doc/6?refresh=true' '{"trace_id":"r8","service":"cart","status":400,"seq":1,"ms":8}'

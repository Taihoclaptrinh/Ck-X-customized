#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace logs --dry-run=client -o yaml | kubectl apply -f -
/tmp/exam-assets/scripts/shared/elastic.sh
/tmp/exam-assets/scripts/shared/kibana.sh
now=$(date -u +%FT%TZ)
./api PUT '/shop-live/_doc/1?refresh=true' '{"service":"cart","status":200,"latency":20,"@timestamp":"'"$now"'"}'
./api PUT '/shop-live/_doc/2?refresh=true' '{"service":"cart","status":500,"latency":300,"@timestamp":"'"$now"'"}'
./api PUT '/shop-live/_doc/3?refresh=true' '{"service":"pay","status":503,"latency":900,"@timestamp":"'"$now"'"}'
./api PUT '/shop-live/_doc/4?refresh=true' '{"service":"cart","status":404,"latency":15,"@timestamp":"'"$now"'"}'

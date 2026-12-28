#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
api() { ./lab a curl -sS -m 2 -w '%{http_code}' -H "Host: $1" "http://192.168.1.20:8080/$2" "${@:3}"; }
[[ $(api shop.test health) == ready200 ]]
tail -1 access.txt | grep -q 'shop.test GET /health 200 200$'
[[ $(api shop.test orders -d test) == created201 ]]
[[ $(api other.test health) == *404 ]]

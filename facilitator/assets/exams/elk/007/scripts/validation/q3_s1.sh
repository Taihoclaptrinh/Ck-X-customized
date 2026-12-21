#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
test -s replay.sh
./api GET /recovered/_search | jq -e '(.hits.hits|sort_by(._id)|map([._id,._source]))==[["a",{"id":"a","status":200}],["c",{"id":"c","status":503}]]'
./api GET /broken/_doc/1 | jq -e '._source.status==200'

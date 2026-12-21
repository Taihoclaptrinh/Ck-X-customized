#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET '/orders/_search?size=10' | jq -e --slurpfile src /tmp/exam-assets/scripts/starter/events.jsonl '(.hits.hits|sort_by(._id)) as $h | ($h|map(._id))==["1","2","3","4"] and ($h|map(._source))==$src'

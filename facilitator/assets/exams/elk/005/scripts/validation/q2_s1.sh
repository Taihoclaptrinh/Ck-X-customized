#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET '/api/saved_objects/_find?type=search' | jq -e 'any(.saved_objects[]; .attributes.title=="Pay failures" and any(.references[]; .type=="index-pattern" and .id=="shop") and (.attributes.columns|contains(["service","status"])) and (.attributes.kibanaSavedObjectMeta.searchSourceJSON|fromjson|.query|.language=="kuery" and (.query|ascii_downcase|gsub("[\\s\\\"]";"")|.=="service:payandstatus>=500" or .=="status>=500andservice:pay")))'

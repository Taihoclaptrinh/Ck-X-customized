#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
ids=$(./api GET '/api/saved_objects/_find?type=search' | jq '[.saved_objects[]|select(.attributes.title=="Pay failures")|.id]')
./api GET '/api/saved_objects/_find?type=dashboard' | jq -e --argjson ids "$ids" 'any(.saved_objects[]; .attributes.title=="Checkout triage" and (.attributes.panelsJSON|fromjson|length>0) and any(.references[]; .type=="search" and (.id as $id | $ids|index($id)!=null)))'

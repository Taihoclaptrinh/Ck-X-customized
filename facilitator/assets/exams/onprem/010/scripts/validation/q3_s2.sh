#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
node=$(head -1 workers)
info=$(kubectl get node "$node" -o json | jq -c .status.nodeInfo)
field q3.txt runtime "$(jq -r .containerRuntimeVersion <<<"$info")"
field q3.txt kubelet "$(jq -r .kubeletVersion <<<"$info")"
k get pods -l app=watch -o json | jq -e --arg n "$node" 'any(.items[]; .spec.nodeName==$n and .status.containerStatuses[0].ready)'

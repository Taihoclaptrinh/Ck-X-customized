#!/bin/bash
ns=runtime
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
pod=$(k get po -l app=worker -o json | jq -ec '.items[] | select(.metadata.deletionTimestamp==null and .status.containerStatuses[0].ready)')
field q2.txt uid "$(jq -er .metadata.uid <<<"$pod")"
field q2.txt container "$(jq -er '.status.containerStatuses[0].containerID | split("://")[1]' <<<"$pod")"

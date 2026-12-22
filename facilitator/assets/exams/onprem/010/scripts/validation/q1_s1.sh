#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
while read -r node; do
    [[ $(kubectl get node "$node" -o jsonpath='{.metadata.labels.pool}') == pay ]]
done < workers
k get ds watch -o json | jq -e '.status.numberReady==2'

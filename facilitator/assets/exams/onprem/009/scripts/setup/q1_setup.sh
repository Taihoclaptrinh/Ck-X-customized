#!/bin/bash
ns=scale
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
workers=$(agent_nodes)
for w in $workers; do
    kubectl label node "$w" pool=shop --overwrite
    kubectl taint node "$w" dedicated=shop:NoSchedule --overwrite
done
k apply -f shop.yaml

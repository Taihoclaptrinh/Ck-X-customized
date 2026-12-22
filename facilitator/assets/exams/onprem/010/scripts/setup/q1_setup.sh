#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
agent_nodes > workers
kubectl label node "$(head -1 workers)" pool=pay --overwrite
k apply -f pay.yaml
k rollout status deploy/pay --timeout=180s
k get pods -l app=pay -o json | jq -r '.items[].metadata.uid' > before

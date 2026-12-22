#!/bin/bash
ns=scale
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get deploy shop -o json | jq -e 'any(.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[]; .topologyKey=="kubernetes.io/hostname" and .labelSelector.matchLabels.app=="shop")'
k get pod -l app=shop -o json | jq -e '[.items[]|select(.metadata.deletionTimestamp==null)|.spec.nodeName|strings|select(contains("agent-"))]|unique|length==2'

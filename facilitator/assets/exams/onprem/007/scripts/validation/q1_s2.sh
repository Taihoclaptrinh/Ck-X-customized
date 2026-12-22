#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
uid=$(k get pod -l app=api -o jsonpath='{.items[0].metadata.uid}')
k get endpointslice -l kubernetes.io/service-name=api -o json | jq -e --arg uid "$uid" 'any(.items[]; .ports[0].port==80 and any(.endpoints[]; .conditions.ready and .targetRef.uid==$uid))'

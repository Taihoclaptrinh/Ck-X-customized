#!/bin/bash
ns=scale
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
ready shop 2
k get deploy shop -o json | jq -e '.spec.strategy.rollingUpdate=={"maxSurge":0,"maxUnavailable":1}'

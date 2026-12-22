#!/bin/bash
ns=latency
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k logs collector -c reader | grep -Fx reloaded
k get pod collector -o json | jq -e 'any(.status.containerStatuses[]; .name=="reader" and .ready and .restartCount==0)'

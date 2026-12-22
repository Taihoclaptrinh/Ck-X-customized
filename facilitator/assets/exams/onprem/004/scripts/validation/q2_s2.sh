#!/bin/bash
ns=runtime
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
id=$(k get pods -l app=worker -o json | jq -er '.items[] | select(.metadata.deletionTimestamp==null and .status.containerStatuses[0].ready) | .status.containerStatuses[0].containerID | split("://")[1]')
sandbox=$(./cri ps | jq -er --arg id "$id" '.containers[] | select(.id==$id) | .podSandboxId')
field q2.txt sandbox "$sandbox"

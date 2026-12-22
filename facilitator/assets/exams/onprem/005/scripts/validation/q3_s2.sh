#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
uid=$(k get job replay -o jsonpath='{.metadata.uid}')
field q3.txt job_uid "$uid"
field q3.txt node "$(k get po -l job-name=replay -o json | jq -er --arg uid "$uid" '.items[] | select(.status.phase=="Succeeded" and any(.metadata.ownerReferences[]; .uid==$uid and .controller))|.spec.nodeName')"

#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
uid=$(k get job incident -o jsonpath='{.metadata.uid}')
k get pods -l job-name=incident -o json | jq -e --arg u "$uid" 'any(.items[]; .spec.serviceAccountName=="auditor" and any(.metadata.ownerReferences[]; .uid==$u and .controller))'

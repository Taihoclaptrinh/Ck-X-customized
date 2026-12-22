#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get job replay -o json | jq -e '.status.succeeded==1 and .spec.template.spec.serviceAccountName=="auditor" and any(.spec.template.spec.containers[0].env[]; .valueFrom.configMapKeyRef.key=="region")'
[[ $(k logs job/replay) == settled:sg ]]

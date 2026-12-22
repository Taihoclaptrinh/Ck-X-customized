#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get cronjob reconcile -o json | jq -e '.spec | .suspend and .concurrencyPolicy=="Forbid" and .jobTemplate.spec.backoffLimit==0 and .jobTemplate.spec.template.spec.serviceAccountName=="auditor"'

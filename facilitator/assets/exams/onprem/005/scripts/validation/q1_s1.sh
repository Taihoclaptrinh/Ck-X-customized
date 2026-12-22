#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get sa auditor -o json | jq -e '.automountServiceAccountToken==false'

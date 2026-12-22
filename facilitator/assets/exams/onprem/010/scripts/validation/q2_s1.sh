#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
node=$(head -1 workers)
uid=$(kubectl get node "$node" -o jsonpath='{.metadata.uid}')
jq -e --arg uid "$uid" '.kind=="Node" and .metadata.uid==$uid and .spec.unschedulable==true' during.json

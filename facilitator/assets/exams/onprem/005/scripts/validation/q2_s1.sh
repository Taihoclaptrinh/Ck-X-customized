#!/bin/bash
ns=ledger
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get cronjob reconcile -o json | jq -e '.spec.jobTemplate.spec.template.spec.containers[0].env | any(.[]; .name=="REGION" and .valueFrom.configMapKeyRef.name=="schedule" and .valueFrom.configMapKeyRef.key=="region") and any(.[]; .name=="TOKEN" and .valueFrom.secretKeyRef.name=="bank" and .valueFrom.secretKeyRef.key=="token")'
k get cm schedule -o json | jq -e '.data=={"region":"sg"}'

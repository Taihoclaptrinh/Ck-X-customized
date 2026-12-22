#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
kubectl get node "$(head -1 workers)" -o json | jq -e --slurpfile r return.json '
  .metadata.uid==$r[0].metadata.uid and (.spec.unschedulable!=true) and ($r[0].spec.unschedulable!=true) and
  any(.status.conditions[]; .type=="Ready" and .status=="True") and any(.status.conditions[]; .type=="DiskPressure" and .status=="False")'

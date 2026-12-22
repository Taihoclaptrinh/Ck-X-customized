#!/bin/bash
ns=scale
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get hpa shop -o json | jq -e '.spec | .scaleTargetRef.kind=="Deployment" and .scaleTargetRef.name=="shop" and .minReplicas==2 and .maxReplicas==2 and any(.metrics[]; .type=="Resource" and .resource.name=="cpu" and .resource.target.type=="Utilization" and .resource.target.averageUtilization==60)'

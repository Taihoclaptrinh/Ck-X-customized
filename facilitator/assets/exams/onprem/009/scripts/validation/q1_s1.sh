#!/bin/bash
ns=scale
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get deploy shop -o json | jq -e '.spec.template.spec | .nodeSelector.pool=="shop" and .containers[0].resources=={"requests":{"cpu":"200m","memory":"32Mi"},"limits":{"cpu":"500m","memory":"96Mi"}} and (.tolerations|length)==1 and (.tolerations[0]| .key=="dedicated" and .value=="shop" and (.operator//"Equal")=="Equal" and .effect=="NoSchedule")'

#!/bin/bash
ns=scale
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get deploy shop -o json | jq -e '.spec.template.spec.containers[0] | .startupProbe.periodSeconds==2 and .startupProbe.failureThreshold==15 and all((.startupProbe,.readinessProbe,.livenessProbe); .httpGet.path=="/" and .httpGet.port==80)'

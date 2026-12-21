#!/bin/bash
set -e
SPEC=$(kubectl get deployment affinity-app -n affinity-lab -o jsonpath='{.spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[0].matchExpressions[0]}')
[[ "$SPEC" == *"practice-zone"* && "$SPEC" == *"In"* && "$SPEC" == *"blue"* ]]

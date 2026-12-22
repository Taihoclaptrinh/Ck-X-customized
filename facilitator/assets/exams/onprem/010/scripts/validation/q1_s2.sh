#!/bin/bash
ns=maint
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
ready pay 2
k get pdb pay -o json | jq -e '.spec.minAvailable==1 and .spec.selector.matchLabels=={"app":"pay"} and .status.expectedPods==2 and .status.disruptionsAllowed==1'

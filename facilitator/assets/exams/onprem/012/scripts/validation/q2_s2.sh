#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt mode 600
field q2.txt owner 0
field q2.txt worker nginx
jq -e '.spec.template.spec.volumes[0].configMap.defaultMode==384' incident.json

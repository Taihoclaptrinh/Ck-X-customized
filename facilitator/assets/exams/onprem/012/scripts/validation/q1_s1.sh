#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get svc checkout -o json | jq -e '.spec.selector=={"app":"web"} and .spec.ports[0].targetPort==80'
field q1.txt ip "$(k get svc checkout -o jsonpath='{.spec.clusterIP}')"
field q1.txt port 80

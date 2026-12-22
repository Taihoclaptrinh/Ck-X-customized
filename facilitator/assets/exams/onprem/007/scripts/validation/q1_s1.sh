#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get svc api -o json | jq -e '.spec | .type=="ClusterIP" and .selector=={"app":"api"} and .ports[0].port==8080 and .ports[0].targetPort==80'

#!/bin/bash
ns=drill
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get po recovery -o json | jq -e '.spec.containers[0].args|index("--data-dir=/work/new")!=null'
for p in source recovery; do k exec "$p" -- etcdctl endpoint health; done
rev=$(k exec recovery -- etcdctl get /orders/release -w json | jq -er '.header.revision')
field q2.txt revision "$rev"

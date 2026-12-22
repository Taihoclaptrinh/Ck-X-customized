#!/bin/bash
ns=drill
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
[[ $(k exec recovery -- etcdctl get /orders/release --print-value-only) == "$(cat /tmp/exam-assets/baseline)" ]]
[[ $(k exec source -- etcdctl get /orders/release --print-value-only) == broken ]]

#!/bin/bash
ns=latency
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
[[ $(k exec collector -c reader -- cat /tmp/active) == verbose ]]

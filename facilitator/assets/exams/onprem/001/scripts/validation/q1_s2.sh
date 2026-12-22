#!/bin/bash
ns=latency
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt swap_io idle
field q1.txt throttled_pct 75

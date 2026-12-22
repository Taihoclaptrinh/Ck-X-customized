#!/bin/bash
ns=latency
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt quota_us 25000
field q2.txt memory_bytes 67108864

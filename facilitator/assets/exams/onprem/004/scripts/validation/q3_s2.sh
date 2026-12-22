#!/bin/bash
ns=runtime
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt b_limit_mib 128
field q3.txt b_delta 1
field q3.txt c_resource ephemeral-storage
field q3.txt c_reason Evicted

#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
[[ -f spool/queue && ! -L spool/queue && $(stat -c %u:%g:%a spool/queue) == 1200:2300:640 ]]
cmp original spool/queue

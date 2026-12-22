#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
[[ $(stat -c %u:%g:%a spool) == 1200:2300:710 && ! -L spool ]]

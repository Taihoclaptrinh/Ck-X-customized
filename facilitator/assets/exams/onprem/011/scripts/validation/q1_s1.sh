#!/bin/bash
ns=drill
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt voters 3
field q1.txt quorum 2
field q1.txt budget 0

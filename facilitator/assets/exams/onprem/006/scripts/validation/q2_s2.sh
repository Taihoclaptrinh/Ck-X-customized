#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt port 30443
field q2.txt rule 50
field q2.txt node w3

#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt partition /dev/vdb2
field q1.txt free_gib 16

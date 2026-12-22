#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt offset_s -720
field q2.txt protocol udp
field q2.txt port 123

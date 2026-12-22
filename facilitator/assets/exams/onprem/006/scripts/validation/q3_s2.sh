#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt outer_bytes 1501
field q3.txt icmp_type 3
field q3.txt icmp_code 4

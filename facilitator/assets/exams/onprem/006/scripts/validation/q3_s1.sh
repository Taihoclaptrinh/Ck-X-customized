#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt pod_mtu 1450
field q3.txt icmp_payload 1422

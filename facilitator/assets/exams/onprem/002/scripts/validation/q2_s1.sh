#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt ssh_port 2222
field q2.txt unit chrony.service

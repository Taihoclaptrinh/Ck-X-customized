#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt reboot yes
field q3.txt device nvme0
field q3.txt return cordoned

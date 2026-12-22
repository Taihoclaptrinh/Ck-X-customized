#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt source /dev/vda1
field q1.txt exhausted inodes
field q1.txt dir /srv/orders/sessions

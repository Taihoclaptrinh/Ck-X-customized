#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q3.txt objects etcd
field q3.txt rows app
field q3.txt loss_min 68

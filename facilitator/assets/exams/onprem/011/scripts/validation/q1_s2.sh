#!/bin/bash
ns=drill
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt cert etcd/peer.crt
field q1.txt decision hold

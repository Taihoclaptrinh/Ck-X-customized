#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt subnet 172.18.17.64/26
field q1.txt vlan 217
field q1.txt bond bond0

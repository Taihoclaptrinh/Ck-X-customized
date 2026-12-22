#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt pod_route 10.244.4.0/24
field q1.txt dev vxlan0
field q1.txt service_cidr 10.96.0.0/12
